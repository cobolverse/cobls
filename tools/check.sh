#!/usr/bin/env bash
# Everything CI checks beyond `cargo test`: offsets and sizes against cobc,
# and that every reference in every sample program resolves.
#   tools/check.sh [COBFRONT_DIR] [CRUSTSMITH_BIN]
set -euo pipefail
cd "$(dirname "$0")/.."
cobls=target/release/cobls
[ -x "$cobls" ] || cargo build --release
probe() { python3 tools/layout_probe.py "$cobls" "$@"; }

echo "== layout vs cobc: tests/corpus under three dialects"
for prog in tests/corpus/layout.cbl tests/corpus/binsizes.cbl tests/corpus/free.cbl; do
  probe "$prog" --std default --binary-size 1-2-4-8
  probe "$prog" --std ibm --binary-size 2-4-8
  probe "$prog" --std mf --binary-size 1--8
done

echo "== layout vs cobc: crustsmith samples"
for prog in tests/crustsmith/*.cbl; do probe "$prog"; done

echo "== every reference resolves"
"$cobls" sweep tests/corpus/layout.cbl tests/corpus/free.cbl tests/crustsmith/*.cbl

if [ -n "${1:-}" ]; then
  echo "== cobfront's own test programs"
  for prog in "$1"/tests/programs/*.cbl; do probe "$prog"; done
  "$cobls" sweep "$1"/tests/programs/*.cbl
fi

if [ -n "${2:-}" ]; then
  echo "== 40 fresh crustsmith programs"
  out=$(mktemp -d)
  "$2" --seed "${CRUSTSMITH_SEED:-$RANDOM}" --programs 40 --outdir "$out" >/dev/null
  for prog in "$out"/*.cbl; do probe "$prog"; done
  "$cobls" sweep "$out"/*.cbl
fi
echo "all checks passed"
