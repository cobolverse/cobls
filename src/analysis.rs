//! One parsed program and everything the server asks of it: declarations,
//! what the word under the cursor names, and where things are.

use std::collections::HashMap;
use std::path::{Path, PathBuf};

use cobfront::ast::{DataItem, Program};
use cobfront::lexer::{TokKind, Token};
use cobfront::{CopyLoader, Extensions, FsLoader, Options, Parsed, Pos};

use crate::layout::{lay_out, BinarySize, Laid};

/// What the server is told by the editor.
#[derive(Debug, Clone, Default)]
pub struct Config {
    /// Copybook directories, searched after the including file's own directory.
    pub include_dirs: Vec<PathBuf>,
    pub ext: Extensions,
    pub binary_size: BinarySize,
}

#[derive(Debug, Clone)]
pub enum DefKind {
    /// A data item (or condition name, or level 66/78), laid out.
    Data {
        laid: Laid,
        section: &'static str,
        /// The enclosing group's def (None for a record, or under a FILLER).
        parent: Option<usize>,
        /// The record's (level 01/77) def; itself for a record.
        record: Option<usize>,
    },
    /// An INDEXED BY name; the index into `defs` of the table it indexes.
    Index { table: usize },
    Paragraph { section: String, statements: usize },
    Section { paragraphs: usize },
    /// A file: its SELECT, and its FD/SD if there is one.
    File { fd: Option<Pos>, sort: bool, assign: String },
    Program,
}

#[derive(Debug, Clone)]
pub struct Def {
    pub name: String,
    pub kind: DefKind,
    /// The name as declared (falls back to the entry's first token).
    pub pos: Pos,
    /// The token index of the name, when found.
    pub tok: Option<usize>,
    /// Enclosing names, innermost first: a data item's groups and record and
    /// FD; a paragraph's section.
    pub ancestors: Vec<String>,
    /// Index into `Analysis::programs`.
    pub program: usize,
}

/// A COPY statement under the cursor.
#[derive(Debug, Clone)]
pub struct CopyHit {
    pub copy: usize,
}

#[derive(Debug, Clone)]
pub enum Hit {
    Def(usize),
    Copy(CopyHit),
}

pub struct Analysis {
    pub parsed: Parsed,
    /// Program names, in the order of `defs`' program numbers (nested ones included).
    pub programs: Vec<String>,
    /// First token of each program, for working out which program a token is in.
    program_start: Vec<usize>,
    pub defs: Vec<Def>,
    by_name: HashMap<String, Vec<usize>>,
    by_tok: HashMap<usize, usize>,
    /// (file, line) -> token indices on that line.
    lines: HashMap<(u32, u32), Vec<usize>>,
    /// Text of every file in `parsed.pre.files`, as read.
    pub texts: Vec<Option<String>>,
}

/// Finds copybooks on disk, but prefers the editor's unsaved text for any
/// file that is open, and remembers what it read.
pub struct EditorLoader<'a> {
    pub fs: FsLoader,
    pub open: &'a HashMap<PathBuf, String>,
    pub read: HashMap<String, String>,
}

impl CopyLoader for EditorLoader<'_> {
    fn load(&mut self, name: &str, library: Option<&str>, from: &str) -> Result<(String, Vec<u8>), String> {
        let (path, bytes) = self.fs.load(name, library, from)?;
        let key = canon(Path::new(&path));
        let text = match self.open.get(&key) {
            Some(t) => t.clone(),
            None => cobfront::source::decode(&bytes),
        };
        self.read.insert(path.clone(), text.clone());
        Ok((path, text.into_bytes()))
    }
}

/// The include tree of the cobpkg project containing `start`, if any:
/// `.cobpkg/include` next to the nearest `cobpkg.toml` above `start`.
/// cobpkg puts each package's copybooks in `<include>/<package>/`, which is
/// where `COPY name OF package` already looks.
pub fn cobpkg_include(start: &Path) -> Option<PathBuf> {
    let start = canon(start);
    start
        .ancestors()
        .find(|d| d.join("cobpkg.toml").is_file())
        .map(|d| d.join(".cobpkg").join("include"))
        .filter(|inc| inc.is_dir())
}

pub fn canon(p: &Path) -> PathBuf {
    std::fs::canonicalize(p).unwrap_or_else(|_| p.to_path_buf())
}

impl Analysis {
    /// Parse `text` as the file at `path`.
    pub fn new(text: &str, path: &Path, cfg: &Config, open: &HashMap<PathBuf, String>) -> Analysis {
        Analysis::new_with(text, path, cfg, open, true)
    }

    /// As [`Analysis::new`], choosing whether undeclared names are errors.
    pub fn new_with(text: &str, path: &Path, cfg: &Config, open: &HashMap<PathBuf, String>, resolve_names: bool) -> Analysis {
        let mut loader = EditorLoader {
            fs: FsLoader {
                include_dirs: cfg.include_dirs.clone(),
                ..Default::default()
            },
            open,
            read: HashMap::new(),
        };
        let opts = Options {
            ext: cfg.ext.clone(),
            resolve_names,
            ..Default::default()
        };
        let parsed = cobfront::parse_source(text, &path.display().to_string(), &mut loader, &opts);
        let mut texts: Vec<Option<String>> = parsed
            .pre
            .files
            .iter()
            .map(|f| loader.read.get(f).cloned())
            .collect();
        if let Some(t) = texts.first_mut() {
            *t = Some(text.to_string());
        }
        Analysis::build(parsed, texts, cfg.binary_size)
    }

    fn build(parsed: Parsed, texts: Vec<Option<String>>, bin: BinarySize) -> Analysis {
        let toks = &parsed.pre.tokens;
        let mut lines: HashMap<(u32, u32), Vec<usize>> = HashMap::new();
        let mut at: HashMap<Pos, usize> = HashMap::new();
        for (i, t) in toks.iter().enumerate() {
            lines.entry((t.pos.file, t.pos.line)).or_default().push(i);
            at.entry(t.pos).or_insert(i);
        }
        let mut a = Analysis {
            programs: vec![],
            program_start: vec![],
            defs: vec![],
            by_name: HashMap::new(),
            by_tok: HashMap::new(),
            lines,
            texts,
            parsed,
        };
        let programs = a.parsed.unit.programs.clone();
        for p in &programs {
            a.add_program(p, &at, bin);
        }
        for (i, d) in a.defs.iter().enumerate() {
            a.by_name.entry(d.name.clone()).or_default().push(i);
            if let Some(t) = d.tok {
                a.by_tok.entry(t).or_insert(i);
            }
        }
        a
    }

    fn name_tok(&self, at: &HashMap<Pos, usize>, pos: Pos, name: &str) -> Option<usize> {
        let start = *at.get(&pos)?;
        let toks = &self.parsed.pre.tokens;
        (start..(start + 4).min(toks.len())).find(|&i| toks[i].kind == TokKind::Word && toks[i].up == name)
    }

    fn push(&mut self, at: &HashMap<Pos, usize>, name: &str, kind: DefKind, pos: Pos, ancestors: Vec<String>, program: usize) -> usize {
        let tok = self.name_tok(at, pos, name);
        let pos = tok.map(|t| self.parsed.pre.tokens[t].pos).unwrap_or(pos);
        self.defs.push(Def {
            name: name.to_string(),
            kind,
            pos,
            tok,
            ancestors,
            program,
        });
        self.defs.len() - 1
    }

    fn add_program(&mut self, p: &Program, at: &HashMap<Pos, usize>, bin: BinarySize) {
        let pi = self.programs.len();
        self.programs.push(p.name.clone());
        self.program_start.push(at.get(&p.pos).copied().unwrap_or(0));
        self.push(at, &p.name, DefKind::Program, p.pos, vec![], pi);

        let fds: HashMap<String, (Pos, bool)> = p
            .data
            .files
            .iter()
            .map(|f| (f.name.clone(), (f.pos, f.sort)))
            .collect();
        for s in &p.environment.files {
            let (fd, sort) = match fds.get(&s.name) {
                Some((pos, sort)) => (Some(*pos), *sort),
                None => (None, false),
            };
            self.push(at, &s.name, DefKind::File { fd, sort, assign: s.assign.join(" ") }, s.pos, vec![], pi);
        }
        // an FD with no SELECT (fd_anywhere and friends) is still a file name
        for f in &p.data.files {
            if !p.environment.files.iter().any(|s| s.name == f.name) {
                self.push(at, &f.name, DefKind::File { fd: Some(f.pos), sort: f.sort, assign: String::new() }, f.pos, vec![], pi);
            }
        }
        for f in &p.data.files {
            self.add_items(&f.records, "FILE", Some(&f.name), pi, at, bin);
        }
        self.add_items(&p.data.working_storage, "WORKING-STORAGE", None, pi, at, bin);
        self.add_items(&p.data.local_storage, "LOCAL-STORAGE", None, pi, at, bin);
        self.add_items(&p.data.linkage, "LINKAGE", None, pi, at, bin);
        self.add_items(&p.data.screen, "SCREEN", None, pi, at, bin);

        if let Some(pd) = &p.procedure {
            for sec in pd.declaratives.iter().chain(pd.sections.iter()) {
                if !sec.name.is_empty() {
                    self.push(at, &sec.name, DefKind::Section { paragraphs: sec.paragraphs.iter().filter(|p| !p.name.is_empty()).count() }, sec.pos, vec![], pi);
                }
                for para in &sec.paragraphs {
                    if para.name.is_empty() {
                        continue;
                    }
                    let statements = para.sentences.iter().map(|s| s.statements.len()).sum();
                    let anc = if sec.name.is_empty() { vec![] } else { vec![sec.name.clone()] };
                    self.push(at, &para.name, DefKind::Paragraph { section: sec.name.clone(), statements }, para.pos, anc, pi);
                }
            }
        }
        for n in &p.nested {
            self.add_program(n, at, bin);
        }
    }

    fn add_items(&mut self, items: &[DataItem], section: &'static str, fd: Option<&str>, pi: usize, at: &HashMap<Pos, usize>, bin: BinarySize) {
        let laid = lay_out(items, bin);
        let mut def_of: Vec<Option<usize>> = vec![None; laid.len()];
        for (i, l) in laid.iter().enumerate() {
            let mut anc = vec![];
            let mut p = l.parent;
            while let Some(j) = p {
                if let Some(n) = &laid[j].name {
                    anc.push(n.clone());
                }
                p = laid[j].parent;
            }
            if let Some(f) = fd {
                anc.push(f.to_string());
            }
            if let Some(n) = l.name.clone() {
                let kind = DefKind::Data { laid: l.clone(), section, parent: None, record: None };
                let d = self.push(at, &n, kind, l.pos, anc.clone(), pi);
                def_of[i] = Some(d);
                for ix in &l.index_names {
                    // INDEXED BY names sit later on the same entry
                    let tok = self.find_word_after(l.pos, ix);
                    let pos = tok.map(|t| self.parsed.pre.tokens[t].pos).unwrap_or(l.pos);
                    self.defs.push(Def {
                        name: ix.clone(),
                        kind: DefKind::Index { table: d },
                        pos,
                        tok,
                        ancestors: anc.clone(),
                        program: pi,
                    });
                }
            }
        }
        for (i, l) in laid.iter().enumerate() {
            let Some(d) = def_of[i] else { continue };
            let pd = l.parent.and_then(|j| def_of[j]);
            let rd = def_of[l.record];
            if let DefKind::Data { parent, record, .. } = &mut self.defs[d].kind {
                *parent = pd;
                *record = rd;
            }
        }
    }

    fn find_word_after(&self, pos: Pos, name: &str) -> Option<usize> {
        let toks = &self.parsed.pre.tokens;
        let start = toks.iter().position(|t| t.pos == pos)?;
        toks[start..]
            .iter()
            .take(200)
            .take_while(|t| t.kind != TokKind::Period)
            .position(|t| t.kind == TokKind::Word && t.up == name)
            .map(|i| start + i)
    }

    pub fn tokens(&self) -> &[Token] {
        &self.parsed.pre.tokens
    }

    /// Index of `path` in the file table.
    pub fn file_index(&self, path: &Path) -> Option<u32> {
        let want = canon(path);
        self.parsed
            .pre
            .files
            .iter()
            .position(|f| canon(Path::new(f)) == want)
            .map(|i| i as u32)
    }

    pub fn file_path(&self, file: u32) -> Option<PathBuf> {
        self.parsed.pre.files.get(file as usize).map(PathBuf::from)
    }

    pub fn line_text(&self, file: u32, line: u32) -> Option<&str> {
        let t = self.texts.get(file as usize)?.as_deref()?;
        t.split('\n').nth(line.checked_sub(1)? as usize).map(|l| l.trim_end_matches('\r'))
    }

    /// What is at `(file, line, col)`? `col` is 1-based and tab-expanded, as
    /// in cobfront's positions.
    pub fn hit(&self, file: u32, line: u32, col: u32) -> Option<Hit> {
        let text = self.line_text(file, line)?;
        let (ws, we, word) = word_at(text, col)?;
        // COPY member names are gone from the token stream: look at the COPY statements
        for (ci, c) in self.parsed.pre.copies.iter().enumerate() {
            if c.pos.file == file && (c.pos.line == line || c.pos.line + 1 == line) {
                let w = word.trim_matches(|ch| ch == '"' || ch == '\'');
                if w.eq_ignore_ascii_case(&c.name) || c.library.as_deref().is_some_and(|l| w.eq_ignore_ascii_case(l)) {
                    // make sure this is the COPY statement's own line, not a later word
                    if c.pos.line == line || !text.to_ascii_uppercase().contains("COPY") {
                        return Some(Hit::Copy(CopyHit { copy: ci }));
                    }
                }
            }
        }
        let toks = &self.parsed.pre.tokens;
        let idx = self
            .lines
            .get(&(file, line))?
            .iter()
            .copied()
            .find(|&i| toks[i].kind == TokKind::Word && toks[i].pos.col >= ws && toks[i].pos.col <= we)?;
        self.resolve(idx).map(Hit::Def)
    }

    /// The token index under `(file, line, col)`, if it is a word.
    pub fn token_at(&self, file: u32, line: u32, col: u32) -> Option<usize> {
        let text = self.line_text(file, line)?;
        let (ws, we, _) = word_at(text, col)?;
        let toks = &self.parsed.pre.tokens;
        self.lines
            .get(&(file, line))?
            .iter()
            .copied()
            .find(|&i| toks[i].kind == TokKind::Word && toks[i].pos.col >= ws && toks[i].pos.col <= we)
    }

    fn program_of(&self, tok: usize) -> Option<usize> {
        self.program_start
            .iter()
            .enumerate()
            .filter(|(_, &s)| s <= tok)
            .max_by_key(|(_, &s)| s)
            .map(|(i, _)| i)
    }

    /// The declaration a word token names, if the program declares it.
    pub fn resolve(&self, idx: usize) -> Option<usize> {
        if let Some(&d) = self.by_tok.get(&idx) {
            return Some(d);
        }
        let toks = &self.parsed.pre.tokens;
        let t = toks.get(idx)?;
        if t.kind != TokKind::Word {
            return None;
        }
        let cands = self.by_name.get(&t.up)?;
        // qualifiers: NAME OF A IN B
        let mut quals = vec![];
        let mut j = idx + 1;
        while j + 1 < toks.len() && (toks[j].is_word("OF") || toks[j].is_word("IN")) && toks[j + 1].kind == TokKind::Word {
            quals.push(toks[j + 1].up.clone());
            j += 2;
        }
        // a name that is itself a qualifier (`X OF REC` with the cursor on REC)
        // is just looked up by name
        let mut c: Vec<usize> = cands
            .iter()
            .copied()
            .filter(|&d| quals.iter().all(|q| self.defs[d].ancestors.contains(q)))
            .collect();
        if c.is_empty() {
            c = cands.clone();
        }
        if c.len() > 1 {
            if let Some(p) = self.program_of(idx) {
                let same: Vec<usize> = c.iter().copied().filter(|&d| self.defs[d].program == p).collect();
                if !same.is_empty() {
                    c = same;
                }
            }
        }
        if c.len() > 1 {
            // after a PERFORM / GO TO, a procedure name wins
            let procedural = idx > 0
                && ["PERFORM", "TO", "THRU", "THROUGH", "INPUT", "OUTPUT", "PROCEDURE"]
                    .iter()
                    .any(|w| toks[idx - 1].is_word(w));
            if let Some(&d) = c.iter().find(|&&d| {
                matches!(self.defs[d].kind, DefKind::Paragraph { .. } | DefKind::Section { .. }) == procedural
            }) {
                return Some(d);
            }
        }
        c.first().copied()
    }

    /// Every token that names `def`, its declaration included.
    pub fn references(&self, def: usize) -> Vec<usize> {
        let name = &self.defs[def].name;
        self.parsed
            .pre
            .tokens
            .iter()
            .enumerate()
            .filter(|(_, t)| t.kind == TokKind::Word && &t.up == name)
            .map(|(i, _)| i)
            .filter(|&i| self.resolve(i) == Some(def))
            .collect()
    }

    /// Where `pos` shows in `file`: itself, or the COPY statement that brought
    /// its copybook in (followed up nested COPYs).
    pub fn pos_in_file(&self, mut pos: Pos, file: u32) -> Option<Pos> {
        for _ in 0..64 {
            if pos.file == file {
                return Some(pos);
            }
            let c = self.parsed.pre.copies.iter().find(|c| c.file == Some(pos.file))?;
            pos = c.pos;
        }
        None
    }

    /// The token index starting exactly at `pos`.
    pub fn token_at_pos(&self, pos: Pos) -> Option<usize> {
        self.lines
            .get(&(pos.file, pos.line))?
            .iter()
            .copied()
            .find(|&i| self.parsed.pre.tokens[i].pos == pos)
    }

    /// The token at `pos`, for its length.
    pub fn token_len_at(&self, pos: Pos) -> u32 {
        self.lines
            .get(&(pos.file, pos.line))
            .and_then(|v| v.iter().find(|&&i| self.parsed.pre.tokens[i].pos == pos))
            .map(|&i| self.parsed.pre.tokens[i].text.chars().count() as u32)
            .unwrap_or(1)
    }

    /// Data definitions laid out, by record, for the `layout` command.
    pub fn data_defs(&self) -> impl Iterator<Item = (&Def, &Laid, &'static str)> {
        self.defs.iter().filter_map(|d| match &d.kind {
            DefKind::Data { laid, section, .. } => Some((d, laid, *section)),
            _ => None,
        })
    }

    /// The record (level 01/77) definition a data def belongs to.
    pub fn record_of(&self, def: usize) -> Option<usize> {
        match &self.defs[def].kind {
            DefKind::Data { record, .. } => *record,
            _ => None,
        }
    }

    /// The data items directly under a group def.
    pub fn children(&self, def: usize) -> Vec<usize> {
        (0..self.defs.len())
            .filter(|&i| matches!(&self.defs[i].kind, DefKind::Data { parent: Some(p), .. } if *p == def))
            .collect()
    }
}

/// The COBOL word around `col` (1-based, tab-expanded): (start col, end col
/// inclusive, text).
pub fn word_at(line: &str, col: u32) -> Option<(u32, u32, String)> {
    let chars = expand(line);
    let i = (col as usize).checked_sub(1)?;
    let is_w = |c: char| c.is_alphanumeric() || matches!(c, '-' | '_' | ':' | '"' | '\'' | '$' | '#' | '@');
    if i >= chars.len() || !is_w(chars[i]) {
        // the cursor just after a word still counts
        if i > 0 && i <= chars.len() && is_w(chars[i - 1]) {
            return word_at(line, col - 1);
        }
        return None;
    }
    let mut s = i;
    while s > 0 && is_w(chars[s - 1]) {
        s -= 1;
    }
    let mut e = i;
    while e + 1 < chars.len() && is_w(chars[e + 1]) {
        e += 1;
    }
    let text: String = chars[s..=e].iter().collect();
    Some((s as u32 + 1, e as u32 + 1, text))
}

/// A line with tabs expanded to 8 columns, as cobfront reads it.
pub fn expand(line: &str) -> Vec<char> {
    let mut v = vec![];
    for c in line.chars() {
        if c == '\t' {
            let n = 8 - v.len() % 8;
            v.extend(std::iter::repeat(' ').take(n));
        } else {
            v.push(c);
        }
    }
    v
}

/// Column (1-based, tab-expanded) to an LSP character offset (UTF-16).
pub fn col_to_utf16(line: &str, col: u32) -> u32 {
    let mut c = 1u32;
    let mut u = 0u32;
    for ch in line.chars() {
        if c >= col {
            return u;
        }
        c = if ch == '\t' { (c - 1) / 8 * 8 + 9 } else { c + 1 };
        u += ch.len_utf16() as u32;
    }
    u + col.saturating_sub(c)
}

/// An LSP character offset (UTF-16) to a column (1-based, tab-expanded).
pub fn utf16_to_col(line: &str, ch16: u32) -> u32 {
    let mut c = 1u32;
    let mut u = 0u32;
    for ch in line.chars() {
        if u >= ch16 {
            return c;
        }
        c = if ch == '\t' { (c - 1) / 8 * 8 + 9 } else { c + 1 };
        u += ch.len_utf16() as u32;
    }
    c + ch16.saturating_sub(u)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn columns_and_utf16() {
        let l = "\tMOVE \u{e9}A TO B";
        // the tab takes columns 1-8; MOVE starts in column 9
        assert_eq!(utf16_to_col(l, 1), 9);
        assert_eq!(col_to_utf16(l, 9), 1);
        // a two-byte character is one UTF-16 unit and one column
        assert_eq!(col_to_utf16(l, 15), 7);
        assert_eq!(utf16_to_col(l, 7), 15);
        assert_eq!(word_at(l, 10).unwrap().2, "MOVE");
        assert_eq!(word_at(l, 13).unwrap().2, "MOVE"); // just after the word
        assert_eq!(word_at("       05 :P:-NAME PIC X.", 12).unwrap().2, ":P:-NAME");
    }
}
