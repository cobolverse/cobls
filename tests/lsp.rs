//! The server end to end, over an in-memory connection.

use std::path::{Path, PathBuf};
use std::thread;
use std::time::Duration;

use lsp_server::{Connection, Message, Notification, Request, RequestId};
use serde_json::{json, Value};

struct Client {
    conn: Connection,
    next: i32,
    server: Option<thread::JoinHandle<()>>,
    /// Notifications that arrived while waiting for a response.
    notes: Vec<Notification>,
}

fn corpus(name: &str) -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/corpus").join(name).canonicalize().unwrap()
}

fn uri(p: &Path) -> String {
    format!("file://{}", p.display())
}

impl Client {
    fn start(init_options: Value) -> Client {
        Client::start_at(&Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/corpus"), init_options)
    }

    fn start_at(root: &Path, init_options: Value) -> Client {
        let (server, client) = Connection::memory();
        let h = thread::spawn(move || cobls::server::run(server).unwrap());
        let mut c = Client { conn: client, next: 1, server: Some(h), notes: vec![] };
        let root = root.to_path_buf();
        let r = c.request(
            "initialize",
            json!({ "capabilities": {}, "rootUri": uri(&root), "initializationOptions": init_options }),
        );
        assert_eq!(r["capabilities"]["hoverProvider"], json!(true));
        c.notify("initialized", json!({}));
        c
    }

    fn request(&mut self, method: &str, params: Value) -> Value {
        let id = RequestId::from(self.next);
        self.next += 1;
        self.conn
            .sender
            .send(Message::Request(Request { id: id.clone(), method: method.into(), params }))
            .unwrap();
        loop {
            match self.conn.receiver.recv_timeout(Duration::from_secs(20)).expect("no answer") {
                Message::Response(r) if r.id == id => {
                    assert!(r.error.is_none(), "{method}: {:?}", r.error);
                    return r.result.unwrap_or(Value::Null);
                }
                Message::Notification(n) => self.notes.push(n),
                _ => {}
            }
        }
    }

    fn notify(&mut self, method: &str, params: Value) {
        self.conn
            .sender
            .send(Message::Notification(Notification { method: method.into(), params }))
            .unwrap();
    }

    fn open(&mut self, path: &Path) -> Value {
        let text = std::fs::read_to_string(path).unwrap();
        self.notify(
            "textDocument/didOpen",
            json!({ "textDocument": { "uri": uri(path), "languageId": "cobol", "version": 1, "text": text } }),
        );
        self.diagnostics_for(path)
    }

    fn diagnostics_for(&mut self, path: &Path) -> Value {
        let want = uri(path);
        loop {
            if let Some(i) = self
                .notes
                .iter()
                .position(|n| n.method == "textDocument/publishDiagnostics" && n.params["uri"] == want)
            {
                return self.notes.remove(i).params["diagnostics"].clone();
            }
            match self.conn.receiver.recv_timeout(Duration::from_secs(20)).expect("no diagnostics") {
                Message::Notification(n) => self.notes.push(n),
                _ => {}
            }
        }
    }

    /// Position of the `nth` occurrence of `word` in the file (0-based line,
    /// character in the middle of the word).
    fn pos(path: &Path, word: &str, nth: usize) -> Value {
        let text = std::fs::read_to_string(path).unwrap();
        let mut seen = 0;
        for (l, line) in text.lines().enumerate() {
            let mut from = 0;
            while let Some(i) = line[from..].find(word) {
                let at = from + i;
                if seen == nth {
                    return json!({ "line": l, "character": at + word.len() / 2 });
                }
                seen += 1;
                from = at + word.len();
            }
        }
        panic!("{word} #{nth} not in {}", path.display());
    }

    fn at(&mut self, method: &str, path: &Path, word: &str, nth: usize) -> Value {
        self.request(
            method,
            json!({
                "textDocument": { "uri": uri(path) },
                "position": Client::pos(path, word, nth),
                "context": { "includeDeclaration": true },
            }),
        )
    }

    fn hover(&mut self, path: &Path, word: &str, nth: usize) -> String {
        let h = self.at("textDocument/hover", path, word, nth);
        h["contents"]["value"].as_str().unwrap_or_default().to_string()
    }
}

impl Drop for Client {
    fn drop(&mut self) {
        let _ = self.conn.sender.send(Message::Request(Request {
            id: RequestId::from(9999),
            method: "shutdown".into(),
            params: Value::Null,
        }));
        let _ = self.conn.sender.send(Message::Notification(Notification {
            method: "exit".into(),
            params: Value::Null,
        }));
        if let Some(h) = self.server.take() {
            let _ = h.join();
        }
    }
}

#[test]
fn diagnostics_clean_and_broken() {
    let mut c = Client::start(json!({}));
    let d = c.open(&corpus("layout.cbl"));
    assert_eq!(d, json!([]), "layout.cbl should parse cleanly");
    let d = c.open(&corpus("broken.cbl"));
    let msgs: Vec<&str> = d.as_array().unwrap().iter().map(|d| d["message"].as_str().unwrap()).collect();
    assert!(msgs.iter().any(|m| m.contains("NO-SUCH-PARA")), "{msgs:?}");
    assert!(msgs.iter().any(|m| m.contains("MISSING-BOOK")), "{msgs:?}");
    // the undeclared name is reported where it is written
    let bad = d.as_array().unwrap().iter().find(|d| d["message"].as_str().unwrap().contains("NO-SUCH-PARA")).unwrap();
    assert_eq!(bad["range"]["start"], Client::pos(&corpus("broken.cbl"), "NO-SUCH-PARA", 0).as_object().map(|p| json!({"line": p["line"], "character": p["character"].as_u64().unwrap() - 6})).unwrap());
}

#[test]
fn hover_shows_offsets_through_copy_replacing() {
    let mut c = Client::start(json!({}));
    let p = corpus("layout.cbl");
    c.open(&p);
    // CUST-REC comes from CUSTREC.cpy with :P: replaced by CUST
    let h = c.hover(&p, "CUST-ID", 0);
    assert!(h.contains("Offset 0, 6 bytes"), "{h}");
    assert!(h.contains("of CUST-REC (120 bytes)"), "{h}");
    assert!(h.contains("copybook `CUSTREC.cpy`"), "{h}");
    let h = c.hover(&p, "CUST-MONTH-CNT", 0);
    assert!(h.contains("Offset 52, 2 bytes"), "{h}");
    assert!(h.contains("CUST-HIST, which occurs 12 times"), "{h}");
    assert!(h.contains("|b|b|"), "{h}");
}

#[test]
fn hover_layouts() {
    let mut c = Client::start(json!({}));
    let p = corpus("layout.cbl");
    c.open(&p);
    let h = c.hover(&p, "P9 ", 0);
    assert!(h.contains("PIC S9(7)V99 COMP-3"), "{h}");
    assert!(h.contains("Offset 6, 5 bytes"), "{h}");
    assert!(h.contains("|d d|d d|d d|d d|d s|"), "{h}");
    let h = c.hover(&p, "S3 ", 0);
    assert!(h.contains("6 bytes"), "{h}");
    assert!(h.contains("|±|d|d|d|d|d|"), "{h}");
    let h = c.hover(&p, "R-PARTS", 0);
    assert!(h.contains("redefines R-DATE"), "{h}");
    assert!(h.contains("| 4 | 2 | 10 R-MM"), "{h}");
    let h = c.hover(&p, "M-VAL", 0);
    assert!(h.contains("Offset 2, 2 bytes"), "{h}");
    let h = c.hover(&p, "RN-BC", 0);
    assert!(h.contains("Offset 4, 8 bytes"), "{h}");
    let h = c.hover(&p, "FLAG-ON", 0);
    assert!(h.contains("Condition name on **FLAGS**"), "{h}");
    let h = c.hover(&p, "SHOW-PARA", 0);
    assert!(h.contains("Paragraph **SHOW-PARA**"), "{h}");
    assert!(h.contains("named in 1 other place"), "{h}");
}

#[test]
fn binary_size_setting_moves_offsets() {
    let mut c = Client::start(json!({ "binarySize": "2-4-8" }));
    let p = corpus("layout.cbl");
    c.open(&p);
    let h = c.hover(&p, "B3 ", 0);
    assert!(h.contains("Offset 4, 2 bytes"), "{h}");
    c.notify("workspace/didChangeConfiguration", json!({ "settings": { "cobls": { "binarySize": "1-2-4-8" } } }));
    c.diagnostics_for(&p);
    let h = c.hover(&p, "B3 ", 0);
    assert!(h.contains("Offset 2, 2 bytes"), "{h}");
}

#[test]
fn definitions() {
    let mut c = Client::start(json!({}));
    let p = corpus("layout.cbl");
    let cpy = corpus("CUSTREC.cpy");
    c.open(&p);
    // COPY member
    let d = c.at("textDocument/definition", &p, "CUSTREC", 0);
    assert_eq!(d["uri"], json!(uri(&cpy)));
    // a data name from a copybook, qualified
    let d = c.at("textDocument/definition", &p, "CUST-NAME", 0);
    assert_eq!(d["uri"], json!(uri(&cpy)));
    assert_eq!(d["range"]["start"]["line"], json!(3));
    // a paragraph
    let d = c.at("textDocument/definition", &p, "SHOW-PARA", 0);
    assert_eq!(d["uri"], json!(uri(&p)));
    assert_eq!(d["range"]["start"], Client::pos(&p, "SHOW-PARA.", 0).as_object().map(|o| json!({"line": o["line"], "character": o["character"].as_u64().unwrap() - 5})).unwrap());
    // an index name
    let d = c.at("textDocument/definition", &p, "CUST-HX", 0);
    assert_eq!(d["uri"], json!(uri(&cpy)));
    // a file
    let d = c.at("textDocument/definition", &p, "CUST-FILE", 1);
    assert_eq!(d["range"]["start"]["line"], Client::pos(&p, "CUST-FILE", 0)["line"]);
}

#[test]
fn references_and_highlights() {
    let mut c = Client::start(json!({}));
    let p = corpus("layout.cbl");
    c.open(&p);
    let r = c.at("textDocument/references", &p, "SHOW-PARA", 0);
    assert_eq!(r.as_array().unwrap().len(), 2, "{r}");
    let h = c.at("textDocument/documentHighlight", &p, "FLAGS ", 0);
    assert_eq!(h.as_array().unwrap().len(), 1, "{h}");
}

#[test]
fn symbols() {
    let mut c = Client::start(json!({}));
    let p = corpus("layout.cbl");
    c.open(&p);
    let s = c.request("textDocument/documentSymbol", json!({ "textDocument": { "uri": uri(&p) } }));
    let prog = &s[0];
    assert_eq!(prog["name"], json!("LAYOUT"));
    let names: Vec<&str> = prog["children"].as_array().unwrap().iter().map(|k| k["name"].as_str().unwrap()).collect();
    for want in ["CUST-REC", "MATRIX", "LS-REC", "MAIN-PARA", "SHOW-PARA", "CUST-FILE"] {
        assert!(names.contains(&want), "{want} not in {names:?}");
    }
    let matrix = prog["children"].as_array().unwrap().iter().find(|k| k["name"] == "MATRIX").unwrap();
    assert!(matrix["detail"].as_str().unwrap().contains("54 B"), "{matrix}");
}

#[test]
fn copybook_on_its_own() {
    let mut c = Client::start(json!({}));
    let cpy = corpus("CUSTREC.cpy");
    let d = c.open(&cpy);
    assert_eq!(d, json!([]), "a copybook alone is not an error");
    let h = c.hover(&cpy, ":P:-BAL", 0);
    assert!(h.contains("Offset 36, 5 bytes"), "{h}");
    let s = c.request("textDocument/documentSymbol", json!({ "textDocument": { "uri": uri(&cpy) } }));
    assert_eq!(s[0]["name"], json!("P-REC"), "{s}");
}

#[test]
fn copybook_with_its_program_open() {
    let mut c = Client::start(json!({}));
    let p = corpus("layout.cbl");
    let cpy = corpus("CUSTREC.cpy");
    c.open(&p);
    c.open(&cpy);
    // the program's COPY ... REPLACING is applied: the first copy names CUST-BAL
    let h = c.hover(&cpy, ":P:-BAL", 0);
    assert!(h.contains("Offset 36, 5 bytes"), "{h}");
    assert!(h.contains("CUST-REC"), "{h}");
    // editing the copybook re-reads the program
    let text = std::fs::read_to_string(&cpy).unwrap().replace("PIC X(30)", "PIC X(31)");
    c.notify(
        "textDocument/didChange",
        json!({ "textDocument": { "uri": uri(&cpy), "version": 2 }, "contentChanges": [{ "text": text }] }),
    );
    c.diagnostics_for(&p);
    let h = c.hover(&p, "CUST-MONTH-CNT", 0);
    assert!(h.contains("Offset 53, 2 bytes"), "{h}");
}

#[test]
fn free_format_and_tabs() {
    let mut c = Client::start(json!({}));
    let p = corpus("free.cbl");
    let d = c.open(&p);
    assert_eq!(d, json!([]));
    let h = c.hover(&p, "TOTAL-AMT", 1);
    assert!(h.contains("Offset 3, 4 bytes"), "{h}");
}

#[test]
fn cobpkg_copy_of_package() {
    // A cobpkg project: `COPY ORDER OF SHOP` resolves through .cobpkg/include
    // with no copybookPaths setting.
    let root = std::env::temp_dir().join(format!("cobls-cobpkg-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&root);
    std::fs::create_dir_all(root.join(".cobpkg/include/SHOP")).unwrap();
    std::fs::create_dir_all(root.join("bin")).unwrap();
    std::fs::write(root.join("cobpkg.toml"), "[package]\nname = \"app\"\nversion = \"0.1.0\"\n").unwrap();
    let cpy = root.join(".cobpkg/include/SHOP/ORDER.cpy");
    std::fs::write(&cpy, "       01 ORDER-REC.\n          05 ORDER-ID   PIC 9(6).\n          05 ORDER-AMT  PIC S9(7)V99 COMP-3.\n").unwrap();
    let p = root.join("bin/app.cbl");
    std::fs::write(
        &p,
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. APP.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       COPY ORDER OF SHOP.\n       PROCEDURE DIVISION.\n           MOVE 1 TO ORDER-ID\n           DISPLAY ORDER-AMT\n           STOP RUN.\n",
    )
    .unwrap();
    let root = root.canonicalize().unwrap();
    let p = p.canonicalize().unwrap();
    let mut c = Client::start_at(&root, json!({}));
    let d = c.open(&p);
    assert_eq!(d, json!([]), "{d}");
    let def = c.at("textDocument/definition", &p, "ORDER-AMT", 0);
    assert_eq!(def["uri"], json!(uri(&root.join(".cobpkg/include/SHOP/ORDER.cpy"))));
    let h = c.hover(&p, "ORDER-AMT", 0);
    assert!(h.contains("5 bytes"), "{h}");
    drop(c);
    let _ = std::fs::remove_dir_all(&root);
}
