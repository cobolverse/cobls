//! cobls: a COBOL language server built on [cobfront].
pub mod analysis;
pub mod hover;
pub mod layout;
// files and URLs: everywhere but the browser (site/wasm)
#[cfg(not(target_arch = "wasm32"))]
pub mod server;
