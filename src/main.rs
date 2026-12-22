//! `cobls`: the language server on stdio, plus `cobls layout FILE` to print
//! every data item's offset and size (what the hovers show).

use std::collections::HashMap;
use std::path::PathBuf;

use cobls::analysis::{Analysis, Config};
use cobls::layout::{usage_name, BinarySize, Kind};

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    match args.first().map(String::as_str) {
        None | Some("--stdio") | Some("serve") => {
            let (conn, io) = lsp_server::Connection::stdio();
            if let Err(e) = cobls::server::run(conn) {
                eprintln!("cobls: {e}");
                std::process::exit(1);
            }
            io.join().ok();
        }
        Some("layout") => layout(&args[1..]),
        Some("sweep") => std::process::exit(sweep(&args[1..])),
        Some("--version") | Some("-V") => println!("cobls {}", env!("CARGO_PKG_VERSION")),
        Some(_) => {
            eprintln!(
                "usage: cobls [--stdio]            run the language server\n       cobls layout FILE [-I DIR]... [--binary-size 1-2-4-8|2-4-8|1--8] [--ext PRESET] [--tsv]\n       cobls sweep FILE... [-I DIR]...   check go-to-definition on every data reference"
            );
            std::process::exit(2);
        }
    }
}

/// For tests on a corpus: every data reference cobfront's walk finds must
/// resolve (go to definition) to a declaration of that name, and every word
/// must hover without a panic. Prints failures; returns the exit code.
fn sweep(args: &[String]) -> i32 {
    use cobfront::visit::{walk_program, Visitor};
    struct Ids(Vec<cobfront::ast::Ident>);
    impl Visitor for Ids {
        fn ident(&mut self, id: &cobfront::ast::Ident) {
            self.0.push(id.clone());
        }
    }
    fn all(p: &cobfront::ast::Program, v: &mut Ids) {
        walk_program(p, v);
        for n in &p.nested {
            all(n, v);
        }
    }
    let (cfg, files) = options(args);
    let mut bad = 0;
    for file in files {
        let text = cobfront::source::decode(&std::fs::read(&file).unwrap_or_default());
        let a = Analysis::new(&text, &file, &cfg, &HashMap::new());
        let mut ids = Ids(vec![]);
        for p in &a.parsed.unit.programs {
            all(p, &mut ids);
        }
        let (mut ok, mut n) = (0, 0);
        for id in &ids.0 {
            // special registers and the like are not declared
            let Some(t) = a.token_at_pos(id.pos) else { continue };
            n += 1;
            match a.resolve(t) {
                Some(d) if a.defs[d].name == id.name => ok += 1,
                Some(d) => {
                    bad += 1;
                    println!("{}:{}:{}: {} resolved to {}", file.display(), id.pos.line, id.pos.col, id.name, a.defs[d].name)
                }
                None if a.parsed.diagnostics.iter().any(|d| d.message.contains(&id.name)) => n -= 1,
                None if ["RETURN-CODE", "SORT-RETURN", "TALLY", "LINAGE-COUNTER", "NUMBER-OF-CALL-PARAMETERS"].contains(&id.name.as_str()) => n -= 1,
                None => {
                    bad += 1;
                    println!("{}:{}:{}: {} did not resolve", file.display(), id.pos.line, id.pos.col, id.name)
                }
            }
        }
        let mut hovers = 0;
        for (i, tok) in a.tokens().iter().enumerate() {
            if tok.kind == cobfront::lexer::TokKind::Word {
                if let Some(d) = a.resolve(i) {
                    let md = cobls::hover::hover(&a, &cobls::analysis::Hit::Def(d));
                    hovers += usize::from(!md.is_empty());
                }
            }
        }
        println!("{}: {ok}/{n} references resolve, {hovers} hovers", file.display());
    }
    i32::from(bad > 0)
}

fn options(args: &[String]) -> (Config, Vec<PathBuf>) {
    let mut cfg = Config::default();
    let mut files = vec![];
    let mut i = 0;
    while i < args.len() {
        match args[i].as_str() {
            "-I" => {
                i += 1;
                cfg.include_dirs.push(PathBuf::from(&args[i]));
            }
            "--ext" => {
                i += 1;
                cfg.ext = cobfront::Extensions::preset(&args[i]).unwrap_or_default();
            }
            f => files.push(PathBuf::from(f)),
        }
        i += 1;
    }
    add_cobpkg_include(&mut cfg, files.first());
    (cfg, files)
}

/// In a cobpkg project, also search its include tree (`COPY x OF pkg`).
fn add_cobpkg_include(cfg: &mut Config, file: Option<&PathBuf>) {
    let dir = file.and_then(|f| f.parent()).map(|d| if d.as_os_str().is_empty() { std::path::Path::new(".") } else { d });
    if let Some(inc) = dir.and_then(cobls::analysis::cobpkg_include) {
        if !cfg.include_dirs.contains(&inc) {
            cfg.include_dirs.push(inc);
        }
    }
}

fn layout(args: &[String]) {
    let mut cfg = Config::default();
    let mut file = None;
    let mut tsv = false;
    let mut i = 0;
    while i < args.len() {
        match args[i].as_str() {
            "-I" => {
                i += 1;
                cfg.include_dirs.push(PathBuf::from(&args[i]));
            }
            "--binary-size" => {
                i += 1;
                cfg.binary_size = BinarySize::parse(&args[i]).unwrap_or_else(|| {
                    eprintln!("cobls: unknown binary size {}", args[i]);
                    std::process::exit(2)
                });
            }
            "--ext" => {
                i += 1;
                cfg.ext = cobfront::Extensions::preset(&args[i]).unwrap_or_default();
            }
            "--tsv" => tsv = true,
            f => file = Some(PathBuf::from(f)),
        }
        i += 1;
    }
    let Some(file) = file else {
        eprintln!("cobls layout: no file");
        std::process::exit(2)
    };
    add_cobpkg_include(&mut cfg, Some(&file));
    let text = match std::fs::read(&file) {
        Ok(b) => cobfront::source::decode(&b),
        Err(e) => {
            eprintln!("cobls: {}: {e}", file.display());
            std::process::exit(1)
        }
    };
    let a = Analysis::new(&text, &file, &cfg, &HashMap::new());
    for d in a.parsed.render_diagnostics() {
        eprintln!("{d}");
    }
    for (d, l, section) in a.data_defs() {
        if matches!(l.kind, Kind::Condition | Kind::Constant) {
            continue;
        }
        let path: Vec<&str> = std::iter::once(d.name.as_str()).chain(d.ancestors.iter().map(String::as_str)).collect();
        if tsv {
            // program, section, level, qualified name, offset, size of one, occurs,
            // unknown, subscripts, quirk (odo: size varies; float-edited: cobc 3.1 is a byte short)
            let quirk = if l.variable {
                "odo"
            } else if cobls::layout::float_edited(l.picture.as_ref()) {
                "float-edited"
            } else {
                "-"
            };
            println!(
                "{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}",
                a.programs[d.program],
                section,
                l.level,
                path.join(" OF "),
                l.offset,
                l.size,
                l.occurs,
                u8::from(l.unknown),
                l.dims,
                quirk
            );
        } else {
            let indent = "  ".repeat(d.ancestors.len().min(10));
            let what = match &l.picture {
                Some(p) => format!("PIC {} {}", p.text, usage_name(l.usage.as_ref())),
                None if l.kind == Kind::Group => "group".into(),
                None => usage_name(l.usage.as_ref()),
            };
            let occ = if l.occurs > 1 { format!(" x{}", l.occurs) } else { String::new() };
            println!("{:>6} {:>6}{:<5} {indent}{:02} {} {what}", l.offset, l.size, occ, l.level, d.name);
        }
    }
}
