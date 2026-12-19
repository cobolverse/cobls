//! The language server: LSP over stdio (or any lsp-server connection).

use std::collections::HashMap;
use std::path::{Path, PathBuf};

use lsp_server::{Connection, ErrorCode, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::Notification as _;
use lsp_types::request::Request as _;
use lsp_types::*;
use serde_json::{json, Value};

use cobfront::Extensions;

use crate::analysis::{canon, col_to_utf16, utf16_to_col, Analysis, Config, DefKind, Hit};
use crate::hover::hover;
use crate::layout::{usage_name, BinarySize, Kind};

pub type Error = Box<dyn std::error::Error + Send + Sync>;

/// Run the server on a connection until the client says `exit`.
pub fn run(conn: Connection) -> Result<(), Error> {
    let (id, params) = conn.initialize_start()?;
    let init: InitializeParams = serde_json::from_value(params)?;
    conn.initialize_finish(
        id,
        json!({
            "capabilities": capabilities(),
            "serverInfo": { "name": "cobls", "version": env!("CARGO_PKG_VERSION") },
        }),
    )?;
    let mut st = State::new(&init);
    for msg in &conn.receiver {
        match msg {
            Message::Request(req) => {
                if conn.handle_shutdown(&req)? {
                    return Ok(());
                }
                let resp = st.request(req);
                conn.sender.send(Message::Response(resp))?;
            }
            Message::Notification(n) => {
                for out in st.notification(n) {
                    conn.sender.send(Message::Notification(out))?;
                }
            }
            Message::Response(_) => {}
        }
    }
    Ok(())
}

pub fn capabilities() -> ServerCapabilities {
    ServerCapabilities {
        text_document_sync: Some(TextDocumentSyncCapability::Kind(TextDocumentSyncKind::FULL)),
        hover_provider: Some(HoverProviderCapability::Simple(true)),
        definition_provider: Some(OneOf::Left(true)),
        references_provider: Some(OneOf::Left(true)),
        document_highlight_provider: Some(OneOf::Left(true)),
        document_symbol_provider: Some(OneOf::Left(true)),
        ..Default::default()
    }
}

/// Where a document's answers come from: its own parse, or (for a copybook)
/// the parse of a program that copies it, or a wrapper program around it.
enum Source {
    Own,
    Owner(Url),
    Wrapper,
}

pub struct State {
    root: Option<PathBuf>,
    /// The settings as given, before relative paths are resolved.
    raw_include: Vec<String>,
    cfg: Config,
    docs: HashMap<Url, String>,
    /// Open documents by canonical path, for the copybook loader.
    open: HashMap<PathBuf, String>,
    analyses: HashMap<Url, Analysis>,
    wrappers: HashMap<Url, Analysis>,
}

pub fn is_copybook(path: &Path) -> bool {
    matches!(
        path.extension().map(|e| e.to_string_lossy().to_ascii_lowercase()).as_deref(),
        Some("cpy" | "copy" | "cpb" | "inc")
    )
}

impl State {
    pub fn new(init: &InitializeParams) -> State {
        #[allow(deprecated)]
        let root = init
            .workspace_folders
            .as_ref()
            .and_then(|f| f.first())
            .and_then(|f| f.uri.to_file_path().ok())
            .or_else(|| init.root_uri.as_ref().and_then(|u| u.to_file_path().ok()));
        let mut st = State {
            root,
            raw_include: vec![],
            cfg: Config::default(),
            docs: HashMap::new(),
            open: HashMap::new(),
            analyses: HashMap::new(),
            wrappers: HashMap::new(),
        };
        st.apply_settings(init.initialization_options.as_ref().unwrap_or(&Value::Null));
        st
    }

    fn apply_settings(&mut self, v: &Value) {
        let v = v.get("cobls").unwrap_or(v);
        if let Some(a) = v.get("copybookPaths").and_then(|a| a.as_array()) {
            self.raw_include = a.iter().filter_map(|s| s.as_str().map(String::from)).collect();
        }
        if let Some(e) = v.get("extensions").and_then(|e| e.as_str()) {
            self.cfg.ext = Extensions::preset(e).unwrap_or_default();
        }
        if let Some(b) = v.get("binarySize").and_then(|e| e.as_str()) {
            self.cfg.binary_size = BinarySize::parse(b).unwrap_or_default();
        }
        self.cfg.include_dirs = self
            .raw_include
            .iter()
            .map(|p| {
                let p = PathBuf::from(p);
                match (&self.root, p.is_relative()) {
                    (Some(r), true) => r.join(p),
                    _ => p,
                }
            })
            .collect();
        // cobpkg projects: `COPY x OF pkg` resolves through the generated tree
        if let Some(inc) = self.root.as_deref().and_then(crate::analysis::cobpkg_include) {
            if !self.cfg.include_dirs.contains(&inc) {
                self.cfg.include_dirs.push(inc);
            }
        }
    }

    fn path_of(uri: &Url) -> PathBuf {
        uri.to_file_path().unwrap_or_else(|_| PathBuf::from(uri.path()))
    }

    /// Re-read a document and everything that copies it. Returns the
    /// diagnostics to publish.
    fn refresh(&mut self, uri: &Url) -> Vec<Notification> {
        let mut touched = vec![uri.clone()];
        let path = Self::path_of(uri);
        if is_copybook(&path) {
            self.wrappers.remove(uri);
            // programs that copy it see the new text
            let owners: Vec<Url> = self
                .analyses
                .iter()
                .filter(|(_, a)| a.file_index(&path).is_some_and(|i| i > 0))
                .map(|(u, _)| u.clone())
                .collect();
            for o in owners {
                self.analyse(&o);
                touched.push(o);
            }
        } else {
            self.analyse(uri);
        }
        touched.iter().filter_map(|u| self.diagnostics(u)).collect()
    }

    fn analyse(&mut self, uri: &Url) {
        let Some(text) = self.docs.get(uri) else { return };
        let path = Self::path_of(uri);
        let a = Analysis::new(text, &path, &self.cfg, &self.open);
        self.analyses.insert(uri.clone(), a);
    }

    fn reanalyse_all(&mut self) -> Vec<Notification> {
        self.wrappers.clear();
        let uris: Vec<Url> = self.docs.keys().cloned().collect();
        for u in &uris {
            if !is_copybook(&Self::path_of(u)) {
                self.analyse(u);
            }
        }
        uris.iter().filter_map(|u| self.diagnostics(u)).collect()
    }

    fn source(&mut self, uri: &Url) -> Option<Source> {
        let path = Self::path_of(uri);
        if !is_copybook(&path) {
            if !self.analyses.contains_key(uri) {
                self.analyse(uri);
            }
            return self.analyses.contains_key(uri).then_some(Source::Own);
        }
        // a program that copies it, if one is open
        let mut owners: Vec<&Url> = self
            .analyses
            .iter()
            .filter(|(_, a)| a.file_index(&path).is_some_and(|i| i > 0))
            .map(|(u, _)| u)
            .collect();
        owners.sort();
        if let Some(o) = owners.first() {
            return Some(Source::Owner((*o).clone()));
        }
        if !self.wrappers.contains_key(uri) {
            let text = self.docs.get(uri).cloned().or_else(|| std::fs::read_to_string(&path).ok())?;
            let a = self.wrapper(&path, &text);
            self.wrappers.insert(uri.clone(), a);
        }
        Some(Source::Wrapper)
    }

    /// A program around a copybook opened on its own: data entries go in
    /// WORKING-STORAGE (under an 01 if they start below level 01), anything
    /// else in the PROCEDURE DIVISION.
    fn wrapper(&self, path: &Path, text: &str) -> Analysis {
        let free = matches!(cobfront::source::detect_format(text), cobfront::source::SourceFormat::Free);
        let first = first_word(text, free);
        let level: Option<u32> = first.as_deref().and_then(|w| w.parse().ok());
        let mut w = String::new();
        if free {
            w.push_str("       >>SOURCE FORMAT FREE\n");
        }
        w.push_str("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. COBLS-COPYBOOK.\n");
        match level {
            Some(l) => {
                w.push_str("       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n");
                if !matches!(l, 1 | 77 | 78) {
                    w.push_str("       01 COPYBOOK.\n");
                }
            }
            None => {
                let looks_like_data = first.as_deref().is_some_and(|f| f.eq_ignore_ascii_case("FD") || f.eq_ignore_ascii_case("SD"));
                if looks_like_data {
                    w.push_str("       DATA DIVISION.\n       FILE SECTION.\n");
                } else {
                    w.push_str("       PROCEDURE DIVISION.\n");
                }
            }
        }
        // :TAG: placeholders would not parse; replace each with its own name
        let mut tags: Vec<String> = vec![];
        let b = text.as_bytes();
        let mut i = 0;
        while i < b.len() {
            if b[i] == b':' {
                let j = (i + 1..b.len()).find(|&j| !(b[j].is_ascii_alphanumeric() || b[j] == b'-')).unwrap_or(b.len());
                if j > i + 1 && j < b.len() && b[j] == b':' {
                    let t = text[i..=j].to_string();
                    if !tags.contains(&t) {
                        tags.push(t);
                    }
                    i = j + 1;
                    continue;
                }
            }
            i += 1;
        }
        w.push_str(&format!("       COPY \"{}\"", path.display()));
        for (n, t) in tags.iter().enumerate() {
            w.push_str(if n == 0 { "\n           REPLACING " } else { "\n                     " });
            w.push_str(&format!("=={t}== BY =={}==", t.trim_matches(':')));
        }
        w.push_str(".\n");
        let main = path.with_file_name(".cobls-wrapper.cbl");
        let mut cfg = self.cfg.clone();
        cfg.ext.top_level_any_level = true;
        let mut open = self.open.clone();
        open.insert(canon(path), text.to_string());
        Analysis::new_with(&w, &main, &cfg, &open, false)
    }

    /// The analysis for a document and the document's index in its file table.
    fn view(&mut self, uri: &Url) -> Option<(&Analysis, u32)> {
        let path = Self::path_of(uri);
        match self.source(uri)? {
            Source::Own => Some((self.analyses.get(uri)?, 0)),
            Source::Owner(o) => {
                let a = self.analyses.get(&o)?;
                let f = a.file_index(&path)?;
                Some((a, f))
            }
            Source::Wrapper => {
                let a = self.wrappers.get(uri)?;
                let f = a.file_index(&path)?;
                Some((a, f))
            }
        }
    }

    fn diagnostics(&mut self, uri: &Url) -> Option<Notification> {
        if !self.docs.contains_key(uri) {
            return None;
        }
        let (a, fi) = self.view(uri)?;
        let mut out = vec![];
        for d in &a.parsed.diagnostics {
            let Some(p) = a.pos_in_file(d.pos, fi) else { continue };
            let mut message = d.message.clone();
            if d.pos.file != fi {
                let f = a.parsed.pre.files.get(d.pos.file as usize).cloned().unwrap_or_default();
                let base = Path::new(&f).file_name().map(|n| n.to_string_lossy().to_string()).unwrap_or(f);
                message = format!("in {base} line {}: {message}", d.pos.line);
            }
            // a diagnostic about a name sits on the name, if it is on the line
            let p = if d.pos.file == fi { name_in_message(a, p, &d.message).unwrap_or(p) } else { p };
            let range = range_of(a, p, a.token_len_at(p));
            out.push(Diagnostic {
                range,
                severity: Some(match d.severity {
                    cobfront::Severity::Error => DiagnosticSeverity::ERROR,
                    cobfront::Severity::Warning => DiagnosticSeverity::WARNING,
                }),
                source: Some("cobls".into()),
                message,
                ..Default::default()
            });
        }
        Some(Notification::new(
            notification::PublishDiagnostics::METHOD.into(),
            PublishDiagnosticsParams {
                uri: uri.clone(),
                diagnostics: out,
                version: None,
            },
        ))
    }

    pub fn notification(&mut self, n: Notification) -> Vec<Notification> {
        match n.method.as_str() {
            notification::DidOpenTextDocument::METHOD => {
                let Ok(p) = serde_json::from_value::<DidOpenTextDocumentParams>(n.params) else { return vec![] };
                let uri = p.text_document.uri;
                self.set_text(&uri, p.text_document.text);
                self.refresh(&uri)
            }
            notification::DidChangeTextDocument::METHOD => {
                let Ok(p) = serde_json::from_value::<DidChangeTextDocumentParams>(n.params) else { return vec![] };
                let uri = p.text_document.uri;
                if let Some(c) = p.content_changes.into_iter().last() {
                    self.set_text(&uri, c.text);
                }
                self.refresh(&uri)
            }
            notification::DidSaveTextDocument::METHOD => {
                let Ok(p) = serde_json::from_value::<DidSaveTextDocumentParams>(n.params) else { return vec![] };
                if let Some(t) = p.text {
                    self.set_text(&p.text_document.uri, t);
                }
                self.refresh(&p.text_document.uri)
            }
            notification::DidCloseTextDocument::METHOD => {
                let Ok(p) = serde_json::from_value::<DidCloseTextDocumentParams>(n.params) else { return vec![] };
                let uri = p.text_document.uri;
                self.docs.remove(&uri);
                self.open.remove(&canon(&Self::path_of(&uri)));
                self.analyses.remove(&uri);
                self.wrappers.remove(&uri);
                vec![Notification::new(
                    notification::PublishDiagnostics::METHOD.into(),
                    PublishDiagnosticsParams { uri, diagnostics: vec![], version: None },
                )]
            }
            notification::DidChangeConfiguration::METHOD => {
                let Ok(p) = serde_json::from_value::<DidChangeConfigurationParams>(n.params) else { return vec![] };
                self.apply_settings(&p.settings);
                self.reanalyse_all()
            }
            _ => vec![],
        }
    }

    fn set_text(&mut self, uri: &Url, text: String) {
        self.open.insert(canon(&Self::path_of(uri)), text.clone());
        self.docs.insert(uri.clone(), text);
    }

    pub fn request(&mut self, req: Request) -> Response {
        let id = req.id.clone();
        let result: Result<Value, String> = match req.method.as_str() {
            request::HoverRequest::METHOD => parse(req).map(|p: HoverParams| json!(self.hover(&p.text_document_position_params))),
            request::GotoDefinition::METHOD => parse(req).map(|p: GotoDefinitionParams| json!(self.definition(&p.text_document_position_params))),
            request::References::METHOD => parse(req).map(|p: ReferenceParams| json!(self.references(&p))),
            request::DocumentHighlightRequest::METHOD => {
                parse(req).map(|p: DocumentHighlightParams| json!(self.highlights(&p.text_document_position_params)))
            }
            request::DocumentSymbolRequest::METHOD => parse(req).map(|p: DocumentSymbolParams| json!(self.symbols(&p.text_document.uri))),
            m => return method_not_found(id, m),
        };
        match result {
            Ok(v) => Response::new_ok(id, v),
            Err(e) => Response::new_err(id, ErrorCode::InvalidParams as i32, e),
        }
    }

    /// The analysis, file index and hit at a position.
    fn hit_at(&mut self, tdp: &TextDocumentPositionParams) -> Option<(Url, Hit)> {
        let uri = tdp.text_document.uri.clone();
        let (a, fi) = self.view(&uri)?;
        let line = tdp.position.line + 1;
        let text = a.line_text(fi, line)?;
        let col = utf16_to_col(text, tdp.position.character);
        let h = a.hit(fi, line, col)?;
        Some((uri, h))
    }

    pub fn hover(&mut self, tdp: &TextDocumentPositionParams) -> Option<Hover> {
        let (uri, h) = self.hit_at(tdp)?;
        let (a, _) = self.view(&uri)?;
        Some(Hover {
            contents: HoverContents::Markup(MarkupContent {
                kind: MarkupKind::Markdown,
                value: hover(a, &h),
            }),
            range: None,
        })
    }

    pub fn definition(&mut self, tdp: &TextDocumentPositionParams) -> Option<GotoDefinitionResponse> {
        let (uri, h) = self.hit_at(tdp)?;
        let (a, _) = self.view(&uri)?;
        let loc = match h {
            Hit::Def(d) => location(a, a.defs[d].pos, a.defs[d].name.chars().count() as u32)?,
            Hit::Copy(c) => {
                let f = a.parsed.pre.copies[c.copy].file?;
                let path = a.file_path(f)?;
                Location {
                    uri: Url::from_file_path(canon(&path)).ok()?,
                    range: Range::default(),
                }
            }
        };
        Some(GotoDefinitionResponse::Scalar(loc))
    }

    pub fn references(&mut self, p: &ReferenceParams) -> Option<Vec<Location>> {
        let (uri, h) = self.hit_at(&p.text_document_position)?;
        let Hit::Def(d) = h else { return None };
        let (a, _) = self.view(&uri)?;
        let decl = a.defs[d].tok;
        let mut out = vec![];
        let mut seen = std::collections::HashSet::new();
        for t in a.references(d) {
            if !p.context.include_declaration && Some(t) == decl {
                continue;
            }
            let tok = &a.tokens()[t];
            // a copybook copied twice gives the same place twice
            if !seen.insert(tok.pos) {
                continue;
            }
            if let Some(l) = location(a, tok.pos, tok.text.chars().count() as u32) {
                out.push(l);
            }
        }
        Some(out)
    }

    pub fn highlights(&mut self, tdp: &TextDocumentPositionParams) -> Option<Vec<DocumentHighlight>> {
        let (uri, h) = self.hit_at(tdp)?;
        let Hit::Def(d) = h else { return None };
        let (a, fi) = self.view(&uri)?;
        let decl = a.defs[d].tok;
        Some(
            a.references(d)
                .into_iter()
                .filter(|&t| a.tokens()[t].pos.file == fi)
                .map(|t| {
                    let tok = &a.tokens()[t];
                    DocumentHighlight {
                        range: range_of(a, tok.pos, tok.text.chars().count() as u32),
                        kind: Some(if Some(t) == decl { DocumentHighlightKind::WRITE } else { DocumentHighlightKind::READ }),
                    }
                })
                .collect(),
        )
    }

    pub fn symbols(&mut self, uri: &Url) -> Option<DocumentSymbolResponse> {
        let (a, fi) = self.view(uri)?;
        let mut out = vec![];
        for (pi, name) in a.programs.iter().enumerate() {
            let mut kids = vec![];
            // records: data defs with no parent
            for (i, d) in a.defs.iter().enumerate() {
                if d.program != pi {
                    continue;
                }
                if let DefKind::Data { parent: None, laid, .. } = &d.kind {
                    if laid.kind != Kind::Condition {
                        if let Some(s) = data_symbol(a, i, fi) {
                            kids.push(s);
                        }
                    }
                }
            }
            for (i, d) in a.defs.iter().enumerate() {
                if d.program != pi {
                    continue;
                }
                let kind = match &d.kind {
                    DefKind::Section { .. } => SymbolKind::NAMESPACE,
                    DefKind::Paragraph { .. } => SymbolKind::FUNCTION,
                    DefKind::File { .. } => SymbolKind::FILE,
                    _ => continue,
                };
                if let Some(s) = symbol(a, i, fi, kind, None, vec![]) {
                    kids.push(s);
                }
            }
            let pdef = a.defs.iter().position(|d| d.program == pi && matches!(d.kind, DefKind::Program));
            match pdef.and_then(|p| symbol(a, p, fi, SymbolKind::MODULE, None, vec![])) {
                // a wrapper program around a copybook is not in the copybook
                Some(mut s) if fi == 0 || a.defs[pdef.unwrap()].pos.file == fi => {
                    s.name = name.clone();
                    s.children = Some(kids);
                    out.push(s);
                }
                _ => out.extend(kids),
            }
        }
        Some(DocumentSymbolResponse::Nested(out))
    }
}

fn data_symbol(a: &Analysis, d: usize, fi: u32) -> Option<DocumentSymbol> {
    let DefKind::Data { laid, .. } = &a.defs[d].kind else { return None };
    let kids: Vec<DocumentSymbol> = a
        .children(d)
        .into_iter()
        .filter(|&c| matches!(&a.defs[c].kind, DefKind::Data { laid, .. } if laid.kind != Kind::Condition))
        .filter_map(|c| data_symbol(a, c, fi))
        .collect();
    let what = match &laid.picture {
        Some(p) => format!("PIC {} {}", p.text, usage_name(laid.usage.as_ref())),
        None if laid.kind == Kind::Group => "group".into(),
        None => usage_name(laid.usage.as_ref()),
    };
    let detail = format!("{:02} · {} · offset {} · {} B", laid.level, what, laid.offset, laid.total());
    let kind = if laid.kind == Kind::Group { SymbolKind::STRUCT } else { SymbolKind::FIELD };
    symbol(a, d, fi, kind, Some(detail), kids)
}

#[allow(deprecated)]
fn symbol(a: &Analysis, d: usize, fi: u32, kind: SymbolKind, detail: Option<String>, kids: Vec<DocumentSymbol>) -> Option<DocumentSymbol> {
    let def = &a.defs[d];
    let p = a.pos_in_file(def.pos, fi)?;
    let len = if p == def.pos { def.name.chars().count() as u32 } else { a.token_len_at(p) };
    let range = range_of(a, p, len);
    Some(DocumentSymbol {
        name: def.name.clone(),
        detail,
        kind,
        tags: None,
        deprecated: None,
        range,
        selection_range: range,
        children: if kids.is_empty() { None } else { Some(kids) },
    })
}

fn name_in_message(a: &Analysis, p: cobfront::Pos, msg: &str) -> Option<cobfront::Pos> {
    let words: Vec<&str> = msg
        .split(|c: char| !(c.is_ascii_alphanumeric() || c == '-' || c == '_'))
        .filter(|w| w.len() > 1)
        .collect();
    a.tokens()
        .iter()
        .filter(|t| t.pos.file == p.file && t.pos.line == p.line && t.pos.col >= p.col)
        .filter(|t| t.kind == cobfront::lexer::TokKind::Word)
        .find(|t| words.iter().any(|w| w.eq_ignore_ascii_case(&t.up)) && !msg.to_ascii_uppercase().starts_with(&t.up))
        .map(|t| t.pos)
}

fn range_of(a: &Analysis, p: cobfront::Pos, len: u32) -> Range {
    let line = a.line_text(p.file, p.line).unwrap_or("");
    let l = p.line.saturating_sub(1);
    Range {
        start: Position::new(l, col_to_utf16(line, p.col)),
        end: Position::new(l, col_to_utf16(line, p.col + len.max(1))),
    }
}

fn location(a: &Analysis, p: cobfront::Pos, len: u32) -> Option<Location> {
    let path = a.file_path(p.file)?;
    let uri = Url::from_file_path(canon(&path)).ok()?;
    Some(Location {
        uri,
        range: range_of(a, p, len),
    })
}

fn first_word(text: &str, free: bool) -> Option<String> {
    for raw in text.lines() {
        let chars: Vec<char> = crate::analysis::expand(raw);
        let body: String = if !free && chars.len() >= 7 {
            if matches!(chars[6], '*' | '/') {
                continue;
            }
            chars[7..chars.len().min(72)].iter().collect()
        } else if free {
            let s: String = chars.iter().collect();
            if s.trim_start().starts_with("*>") || s.trim_start().starts_with(">>") {
                continue;
            }
            s
        } else {
            continue;
        };
        if let Some(w) = body.split_whitespace().next() {
            return Some(w.trim_end_matches('.').to_string());
        }
    }
    None
}

fn parse<T: serde::de::DeserializeOwned>(req: Request) -> Result<T, String> {
    serde_json::from_value(req.params).map_err(|e| e.to_string())
}

fn method_not_found(id: RequestId, m: &str) -> Response {
    Response::new_err(id, ErrorCode::MethodNotFound as i32, format!("cobls does not handle {m}"))
}
