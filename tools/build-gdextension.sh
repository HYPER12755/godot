#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CRATE="$ROOT/studio/packages/rust-core"
OUT="$ROOT/binaries/linux/x86_64/libgametemplate.so"

mkdir -p "$(dirname "$OUT")"
CARGO_HOME="${CARGO_HOME:-/opt/rust/cargo}" cargo build --release --manifest-path "$CRATE/Cargo.toml"
cp "$CRATE/target/release/libgametemplate.so" "$OUT"
printf 'built %s\n' "$OUT"
