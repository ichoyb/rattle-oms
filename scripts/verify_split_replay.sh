#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

base=target/split-ready
mkdir -p "$base"
export CARGO_NET_OFFLINE=true
stream=${SPLIT_STREAM:-"$base/split.bin"}
py=${PYTHON:-python3}
"$py" -B reference/verify_replay.py --input "$stream" --generate
# Isolated release paths prevent one feature build from replacing the other.
cargo build --release --offline --locked -p oms-cli --target-dir "$base/safe"
cargo build --release --offline --locked -p oms-cli --features unsafe-unchecked --target-dir "$base/unchecked"
"$py" -B -u reference/verify_replay.py --input "$stream" \
  --rust "$base/safe/release/oms-cli" "$base/unchecked/release/oms-cli"
