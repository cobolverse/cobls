//! cobls in the browser: a program in, every data item's place in its record out,
//! with the hover text the editor would show.

use cobls::analysis::{Analysis, Config, DefKind, Hit};
use cobls::hover::{byte_map, hover};
use cobls::layout::{usage_name, BinarySize, Kind};
use serde_json::{json, Value};
use std::collections::HashMap;
use std::path::Path;

/// `{"source": text, "binarySize": "1-2-4-8"}` to `{"items": [...], "words": [...], "diagnostics": [...]}`.
fn answer(req: &Value) -> Value {
    let cfg = Config {
        binary_size: req["binarySize"].as_str().and_then(BinarySize::parse).unwrap_or_default(),
        ..Default::default()
    };
    let a = Analysis::new(req["source"].as_str().unwrap_or(""), Path::new("prog.cbl"), &cfg, &HashMap::new());
    let items: Vec<Value> = a
        .defs
        .iter()
        .enumerate()
        .map(|(i, d)| {
            let text = hover(&a, &Hit::Def(i));
            let DefKind::Data { laid, parent, record, .. } = &d.kind else {
                return json!({ "name": d.name, "line": d.pos.line, "hover": text });
            };
            json!({
                "name": d.name, "line": d.pos.line, "hover": text, "level": laid.level, "offset": laid.offset, "size": laid.size,
                "occurs": laid.occurs, "group": laid.kind == Kind::Group, "stored": matches!(laid.kind, Kind::Group | Kind::Elementary),
                "usage": usage_name(laid.usage.as_ref()), "bytes": byte_map(laid), "redefines": laid.redefines,
                "parent": parent, "record": record, "unknown": laid.unknown,
            })
        })
        .collect();
    // every word in the source that names something: where it is, and which item
    let words: Vec<Value> = a
        .tokens()
        .iter()
        .enumerate()
        .filter(|(_, t)| t.pos.file == 0)
        .filter_map(|(i, t)| a.resolve(i).map(|d| json!([t.pos.line, t.pos.col, t.text.chars().count(), d])))
        .collect();
    json!({ "items": items, "words": words, "diagnostics": a.parsed.render_diagnostics() })
}

// The page's side of this is loadWasm() in ../../kit.js: alloc(n), write a JSON
// request there, run(ptr, n), then read out_len() bytes at out_ptr().
static mut OUT: Vec<u8> = Vec::new();

#[no_mangle]
pub extern "C" fn alloc(n: usize) -> *mut u8 {
    let mut v = Vec::<u8>::with_capacity(n.max(1));
    let p = v.as_mut_ptr();
    std::mem::forget(v);
    p
}

#[no_mangle]
pub extern "C" fn out_ptr() -> *const u8 {
    unsafe { (*std::ptr::addr_of!(OUT)).as_ptr() }
}

#[no_mangle]
pub extern "C" fn out_len() -> usize {
    unsafe { (*std::ptr::addr_of!(OUT)).len() }
}

/// # Safety
/// `p` must come from `alloc(n)`, filled with `n` bytes. The buffer is freed here.
#[no_mangle]
pub unsafe extern "C" fn run(p: *mut u8, n: usize) {
    let bytes = Vec::from_raw_parts(p, n, n.max(1));
    let reply = match serde_json::from_slice::<Value>(&bytes) {
        Ok(req) => answer(&req),
        Err(e) => json!({ "error": e.to_string() }),
    };
    *std::ptr::addr_of_mut!(OUT) = serde_json::to_vec(&reply).unwrap_or_default();
}
