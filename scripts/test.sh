#!/usr/bin/env bash
set -euo pipefail

PKL_BIN="${PKL_BIN:-pkl}"
BIRD_BIN="${BIRD_BIN:-bird}"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

"$PKL_BIN" --version
"$BIRD_BIN" --version

"$PKL_BIN" eval examples/full.pkl > "$tmpdir/full.conf"
diff -u tests/full.expected.conf "$tmpdir/full.conf"

"$PKL_BIN" eval examples/minimal.pkl > "$tmpdir/minimal.conf"
"$PKL_BIN" test tests/full.pkl

if "$PKL_BIN" eval tests/invalid-interface-multihop.pkl > "$tmpdir/invalid.out" 2>&1; then
  echo "invalid-interface-multihop.pkl unexpectedly passed" >&2
  exit 1
fi

"$BIRD_BIN" -p -c "$tmpdir/full.conf"
echo "pkl-bird tests passed"
