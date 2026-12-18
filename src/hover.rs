//! Hover text: what a name is, and for data, where its bytes are.

use cobfront::ast::{PicCategory, Usage};
use cobfront::source::SourceFormat;

use crate::analysis::{Analysis, DefKind, Hit};
use crate::layout::{usage_name, Kind, Laid};

/// Markdown for whatever `hit` is.
pub fn hover(a: &Analysis, hit: &Hit) -> String {
    match hit {
        Hit::Def(d) => def_hover(a, *d),
        Hit::Copy(c) => copy_hover(a, c.copy),
    }
}

fn bytes(n: u32) -> String {
    if n == 1 {
        "1 byte".into()
    } else {
        format!("{n} bytes")
    }
}

/// The declaration as written, period included (at most 4 lines), with a
/// fixed-format sequence area and identification area cut off.
pub fn decl_source(a: &Analysis, d: usize) -> Option<String> {
    let def = &a.defs[d];
    // start from the entry's first token (the level number, for data)
    let start = match &def.kind {
        DefKind::Data { laid, .. } => laid.pos,
        _ => def.pos,
    };
    let fixed = !matches!(a.parsed.pre.format, Some(SourceFormat::Free));
    let mut out = vec![];
    for l in start.line.. {
        let Some(raw) = a.line_text(start.file, l) else { break };
        let chars: Vec<char> = crate::analysis::expand(raw);
        let body: String = if fixed && chars.len() >= 7 && chars[..6].iter().all(|c| c.is_ascii_digit() || *c == ' ') {
            if chars[6] == '*' || chars[6] == '/' {
                continue;
            }
            chars[7..chars.len().min(72)].iter().collect()
        } else {
            chars.iter().collect()
        };
        let body = if l == start.line {
            let skip = (start.col as usize).saturating_sub(if fixed { 8 } else { 1 });
            body.chars().skip(skip).collect::<String>()
        } else {
            body
        };
        let done = body.trim_end().ends_with('.');
        out.push(body.trim_end().to_string());
        if done || out.len() >= 4 {
            break;
        }
    }
    let text = out
        .iter()
        .enumerate()
        .map(|(i, l)| if i == 0 { l.trim().to_string() } else { format!("    {}", l.trim()) })
        .collect::<Vec<_>>()
        .join("\n");
    if text.trim().is_empty() {
        None
    } else {
        Some(text)
    }
}

fn where_declared(a: &Analysis, d: usize) -> String {
    let def = &a.defs[d];
    if def.pos.file == 0 {
        format!("line {}", def.pos.line)
    } else {
        let f = a.parsed.pre.files.get(def.pos.file as usize).cloned().unwrap_or_default();
        let base = std::path::Path::new(&f)
            .file_name()
            .map(|n| n.to_string_lossy().to_string())
            .unwrap_or(f);
        format!("copybook `{}` line {}", base, def.pos.line)
    }
}

fn def_hover(a: &Analysis, d: usize) -> String {
    let def = &a.defs[d];
    let mut md = String::new();
    if let Some(src) = decl_source(a, d) {
        md.push_str(&format!("```cobol\n{src}\n```\n"));
    }
    match &def.kind {
        DefKind::Data { laid, section, .. } => data_hover(a, d, laid, section, &mut md),
        DefKind::Index { table } => {
            let t = &a.defs[*table];
            md.push_str(&format!("Index name for **{}**", t.name));
            if let DefKind::Data { laid, .. } = &t.kind {
                md.push_str(&format!(" ({} occurrences of {})", laid.occurs, bytes(laid.size)));
            }
            md.push_str(". USAGE INDEX, 4 bytes, holds a byte displacement into the table.\n");
        }
        DefKind::Paragraph { section, statements } => {
            let refs = a.references(d).len().saturating_sub(1);
            md.push_str(&format!("Paragraph **{}**", def.name));
            if !section.is_empty() {
                md.push_str(&format!(" in section {section}"));
            }
            md.push_str(&format!(
                " · {} statement{} · named in {} other place{}\n",
                statements,
                if *statements == 1 { "" } else { "s" },
                refs,
                if refs == 1 { "" } else { "s" }
            ));
        }
        DefKind::Section { paragraphs } => {
            let refs = a.references(d).len().saturating_sub(1);
            md.push_str(&format!(
                "Section **{}** · {} paragraph{} · named in {} other place{}\n",
                def.name,
                paragraphs,
                if *paragraphs == 1 { "" } else { "s" },
                refs,
                if refs == 1 { "" } else { "s" }
            ));
        }
        DefKind::File { fd, sort, assign } => {
            md.push_str(&format!("{} **{}**", if *sort { "Sort file" } else { "File" }, def.name));
            if !assign.is_empty() {
                md.push_str(&format!(" · ASSIGN TO {assign}"));
            }
            md.push('\n');
            let recs: Vec<(String, u32)> = a
                .data_defs()
                .filter(|(r, l, s)| *s == "FILE" && l.parent.is_none() && r.program == def.program && r.ancestors.last() == Some(&def.name))
                .map(|(r, l, _)| (r.name.clone(), l.total()))
                .collect();
            if !recs.is_empty() {
                let max = recs.iter().map(|r| r.1).max().unwrap_or(0);
                md.push_str(&format!(
                    "\nRecords ({} max): {}\n",
                    bytes(max),
                    recs.iter().map(|(n, s)| format!("{n} ({s})")).collect::<Vec<_>>().join(", ")
                ));
            } else if fd.is_none() {
                md.push_str("\nNo FD for this file.\n");
            }
        }
        DefKind::Program => md.push_str(&format!("Program **{}**\n", def.name)),
    }
    md.push_str(&format!("\n*{}*", where_declared(a, d)));
    md
}

fn data_hover(a: &Analysis, d: usize, l: &Laid, section: &str, md: &mut String) {
    let def = &a.defs[d];
    let rec = a.record_of(d).map(|r| &a.defs[r]);
    let rec_size = rec.and_then(|r| match &r.kind {
        DefKind::Data { laid, .. } => Some(laid.total()),
        _ => None,
    });
    match l.kind {
        Kind::Condition => {
            md.push_str(&format!("Condition name on **{}**", def.ancestors.first().cloned().unwrap_or_default()));
            md.push_str(&format!(" (offset {}, {})\n", l.offset, bytes(l.size)));
            return;
        }
        Kind::Constant => {
            md.push_str(&format!("Constant **{}**, no storage\n", def.name));
            return;
        }
        _ => {}
    }
    // where
    let mut head = format!("**Offset {}, {}**", l.offset, bytes(l.size));
    if l.occurs > 1 {
        head = format!("**Offset {}, {} × {} = {}**", l.offset, bytes(l.size), l.occurs, bytes(l.total()));
    }
    md.push_str(&head);
    match (rec, rec_size) {
        (Some(r), Some(rs)) if r.name != def.name => md.push_str(&format!(
            " · bytes {}–{} of {} ({})",
            l.offset + 1,
            l.offset + l.total(),
            r.name,
            bytes(rs)
        )),
        _ => md.push_str(&format!(" · {section}")),
    }
    if let Some(r) = &l.redefines {
        md.push_str(&format!(" · redefines {r}"));
    }
    md.push('\n');
    if l.occurs > 1 {
        md.push_str(&format!(
            "\nOccurrence *n* starts at offset {} + {}·(*n*−1).\n",
            l.offset, l.size
        ));
    }
    // inside a table: say which one, and the stride
    let mut up = match &def.kind {
        DefKind::Data { parent, .. } => *parent,
        _ => None,
    };
    while let Some(p) = up {
        if let DefKind::Data { laid: pl, parent, .. } = &a.defs[p].kind {
            if pl.occurs > 1 {
                md.push_str(&format!(
                    "\nInside {}, which occurs {} times every {}: in occurrence *n* this item is at offset {} + {}·(*n*−1).\n",
                    a.defs[p].name,
                    pl.occurs,
                    bytes(pl.size),
                    l.offset,
                    pl.size
                ));
                break;
            }
            up = *parent;
        } else {
            break;
        }
    }
    match l.kind {
        Kind::Elementary => {
            if let Some(desc) = describe(l) {
                md.push_str(&format!("\n{desc}\n"));
            }
            if let Some(map) = byte_map(l) {
                md.push_str(&format!("\n`{map}`\n"));
            }
        }
        Kind::Group => {
            let kids = a.children(d);
            if !kids.is_empty() {
                md.push_str("\n| Offset | Bytes | Item |\n|---:|---:|---|\n");
                for &c in kids.iter().take(40) {
                    if let DefKind::Data { laid: cl, .. } = &a.defs[c].kind {
                        if matches!(cl.kind, Kind::Condition | Kind::Constant) {
                            continue;
                        }
                        let what = match &cl.picture {
                            Some(p) => format!("PIC {} {}", p.text, usage_name(cl.usage.as_ref())),
                            None if cl.kind == Kind::Group => "group".into(),
                            None => usage_name(cl.usage.as_ref()),
                        };
                        let size = if cl.occurs > 1 {
                            format!("{}×{}", cl.size, cl.occurs)
                        } else {
                            cl.size.to_string()
                        };
                        md.push_str(&format!(
                            "| {} | {} | {:02} {} · {} |\n",
                            cl.offset, size, cl.level, a.defs[c].name, what
                        ));
                    }
                }
                if kids.len() > 40 {
                    md.push_str(&format!("| | | … {} more |\n", kids.len() - 40));
                }
            }
        }
        Kind::Renames => md.push_str("\nRENAMES: an alias over this range of the record.\n"),
        _ => {}
    }
    if l.unknown {
        md.push_str("\n⚠ Some sizes here could not be worked out.\n");
    }
    for n in &l.notes {
        md.push_str(&format!("\n*{n}*\n"));
    }
}

/// What the bytes of an elementary item hold, in a sentence.
pub fn describe(l: &Laid) -> Option<String> {
    let p = l.picture.as_ref();
    let digits = p.map(|p| p.digits).unwrap_or(0);
    let scale = p.map(|p| p.scale).unwrap_or(0);
    let signed = p.is_some_and(|p| p.signed);
    let num = |kind: &str| {
        let mut s = format!("{kind}: {digits} digit{}", if digits == 1 { "" } else { "s" });
        if scale > 0 {
            s.push_str(&format!(", {scale} after the decimal point"));
        } else if scale < 0 {
            s.push_str(&format!(", scaled by 10^{}", -scale));
        }
        s.push_str(if signed { ", signed" } else { ", unsigned" });
        s
    };
    Some(match l.usage.as_ref() {
        None | Some(Usage::Display) => match p?.category {
            PicCategory::Numeric => {
                let sign = match &l.sign {
                    _ if !signed => String::new(),
                    Some(s) if s.separate => format!(
                        ". The sign is a separate `+`/`-` byte at the {}",
                        if s.leading { "front" } else { "end" }
                    ),
                    Some(s) if s.leading => ". The sign is overpunched on the first digit".into(),
                    _ => ". The sign is overpunched on the last digit".into(),
                };
                format!("{}. One digit per byte (zoned decimal){sign}.", num("Zoned decimal"))
            }
            PicCategory::NumericEdited => format!("Numeric edited, {} characters, for display.", p?.size),
            PicCategory::Alphanumeric => format!("Alphanumeric, {} character{}.", p?.size, if p?.size == 1 { "" } else { "s" }),
            PicCategory::Alphabetic => format!("Alphabetic, {} characters.", p?.size),
            PicCategory::AlphanumericEdited => format!("Alphanumeric edited, {} characters.", p?.size),
            PicCategory::National | PicCategory::NationalEdited => {
                format!("National, {} characters of 2 bytes each.", p?.size)
            }
            PicCategory::Boolean => format!("Boolean, {} positions.", p?.size),
        },
        Some(Usage::Binary) => format!("{}. Big-endian two's complement binary (BINARY/COMP/COMP-4).", num("Binary")),
        Some(Usage::NativeBinary { word }) => format!("{}. Native binary ({word}): little-endian on x86-64 and ARM.", num("Binary")),
        Some(Usage::Packed) => format!(
            "{}. Packed decimal: two digits per byte, sign in the last half-byte (C +, D −, F unsigned).",
            num("Packed decimal")
        ),
        Some(Usage::PackedUnsigned) => format!("{}. Packed decimal with no sign half-byte (COMP-6).", num("Packed decimal")),
        Some(Usage::Float { word }) => format!("Floating point ({word}), IEEE 754, {}.", bytes(l.size)),
        Some(Usage::FixedBinary { word, signed }) => format!(
            "{word}: {} binary integer, native byte order, {}.",
            if *signed { "signed" } else { "unsigned" },
            bytes(l.size)
        ),
        Some(Usage::Index) => "USAGE INDEX: a native integer.".into(),
        Some(Usage::Pointer { word }) => format!("{word}: an address."),
        Some(Usage::National) => "USAGE NATIONAL: 2 bytes per character.".into(),
        Some(Usage::Other { word }) => format!("USAGE {word}."),
    })
}

/// A picture of the bytes, for numeric items of up to 18 bytes:
/// `|d d|d d|d s|` for packed decimal, `|d|d|d±|` for zoned.
pub fn byte_map(l: &Laid) -> Option<String> {
    if l.size == 0 || l.size > 18 {
        return None;
    }
    let p = l.picture.as_ref();
    let signed = p.is_some_and(|p| p.signed);
    let cells: Vec<String> = match l.usage.as_ref() {
        Some(Usage::Packed) | Some(Usage::PackedUnsigned) => {
            let nibbles = l.size * 2;
            let digits = p.map(|p| p.digits).unwrap_or(0);
            let with_sign = matches!(l.usage, Some(Usage::Packed));
            let pad = nibbles - digits - u32::from(with_sign);
            let mut n: Vec<&str> = vec![];
            n.extend(std::iter::repeat("0").take(pad as usize));
            n.extend(std::iter::repeat("d").take(digits as usize));
            if with_sign {
                n.push("s");
            }
            n.chunks(2).map(|c| c.join(" ")).collect()
        }
        None | Some(Usage::Display) if p.is_some_and(|p| p.category == PicCategory::Numeric) => {
            let digits = p.map(|p| p.size).unwrap_or(0) as usize;
            let mut v: Vec<String> = vec!["d".into(); digits];
            match &l.sign {
                _ if !signed => {}
                Some(s) if s.separate && s.leading => v.insert(0, "±".into()),
                Some(s) if s.separate => v.push("±".into()),
                Some(s) if s.leading => v[0] = "d±".into(),
                _ => {
                    if let Some(x) = v.last_mut() {
                        *x = "d±".into()
                    }
                }
            }
            v
        }
        Some(Usage::Binary) | Some(Usage::NativeBinary { .. }) if p.is_some_and(|p| p.category == PicCategory::Numeric) => {
            let mut v = vec!["b".to_string(); l.size as usize];
            if let (Some(Usage::Binary), Some(first)) = (l.usage.as_ref(), v.first_mut()) {
                *first = if signed { "±b".into() } else { "b".into() };
            }
            v
        }
        _ => return None,
    };
    Some(format!("|{}|", cells.join("|")))
}

fn copy_hover(a: &Analysis, ci: usize) -> String {
    let c = &a.parsed.pre.copies[ci];
    let mut md = format!("**COPY {}**", c.name);
    if let Some(l) = &c.library {
        md.push_str(&format!(" OF {l}"));
    }
    if c.replacing {
        md.push_str(" REPLACING …");
    }
    md.push('\n');
    match c.file {
        Some(f) => {
            let path = a.parsed.pre.files.get(f as usize).cloned().unwrap_or_default();
            md.push_str(&format!("\n`{path}`\n"));
            // records and top-level items the copybook declares
            let tops: Vec<String> = a
                .defs
                .iter()
                .enumerate()
                .filter(|(_, d)| d.pos.file == f)
                .filter_map(|(i, d)| match &d.kind {
                    DefKind::Data { laid, parent, .. } => {
                        let top = match parent {
                            None => true,
                            Some(p) => a.defs[*p].pos.file != f,
                        };
                        (top && !matches!(laid.kind, Kind::Condition)).then(|| {
                            let _ = i;
                            format!("{:02} {} ({}, offset {})", laid.level, d.name, bytes(laid.total()), laid.offset)
                        })
                    }
                    DefKind::Paragraph { .. } => Some(format!("paragraph {}", d.name)),
                    _ => None,
                })
                .take(20)
                .collect();
            if !tops.is_empty() {
                md.push_str("\nDeclares:\n");
                for t in tops {
                    md.push_str(&format!("- {t}\n"));
                }
            }
        }
        None => md.push_str("\n⚠ Copybook not found.\n"),
    }
    md
}
