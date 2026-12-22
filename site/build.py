#!/usr/bin/env python3
"""Build the GitHub Pages site: python3 site/build.py [--out _site]

Compiles cobls itself to WebAssembly (site/wasm) and copies the page.
Needs Rust with the wasm32-unknown-unknown target.
"""
import argparse
import json
import pathlib
import shutil
import subprocess

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
PAGE = ["index.html", "kit.css", "theme.css", "kit.js", "app.js", "fonts"]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="_site")
    out = pathlib.Path(ap.parse_args().out)
    shutil.rmtree(out, ignore_errors=True)
    (out / "data").mkdir(parents=True)
    for name in PAGE:
        (shutil.copytree if (HERE / name).is_dir() else shutil.copy)(HERE / name, out / name)

    subprocess.run(["cargo", "build", "--release", "--target", "wasm32-unknown-unknown",
                    "--manifest-path", HERE / "wasm/Cargo.toml"], check=True)
    shutil.copy(HERE / "wasm/target/wasm32-unknown-unknown/release/cobls_web.wasm", out / "cobls.wasm")

    commit = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    source = (HERE / "customer.cbl").read_text()
    (out / "data/site.json").write_text(json.dumps({"commit": commit, "source": source}))
    print(f"built {out}")


if __name__ == "__main__":
    main()
