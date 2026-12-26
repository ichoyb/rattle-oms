#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ $# == 0 ]] || exit 2
base=$PWD
export PYTHON=${PYTHON:-python3}
export CARGO_NET_OFFLINE=true RUSTUP_AUTO_INSTALL=0
mkdir -p target/split-bench
result=$(mktemp -d "$PWD/target/split-bench/frozen.XXXXXXXX")
echo "Frozen rehearsal: $result"
{
  "$PYTHON" -B reference/freeze_split.py "$result/source.tar" | tee "$result/source.sha256"
  mkdir "$result/clean"
  tar -xf "$result/source.tar" -C "$result/clean"
  cd "$result/clean"
  mkdir -p target/split-proof-16
  for path in split-tools upstream split-proof-16/upstream; do
    ln -s "$base/target/$path" "target/$path"
  done
  for mode in safe unchecked; do
    flags=(--offline --locked --workspace)
    if [[ "$mode" == unchecked ]]; then flags+=(--features oms-cli/unsafe-unchecked); fi
    echo "cargo test ${flags[*]}"
    cargo test "${flags[@]}"
    echo "cargo clippy ${flags[*]} --all-targets -- -D warnings"
    cargo clippy "${flags[@]}" --all-targets -- -D warnings
  done
  ./scripts/verify_split_ready.sh
  ./scripts/verify_split_bench.sh --rehearse
  "$PYTHON" -B reference/check_split_controls.py target/split-bench/run.*
  cmp target/split-ready/run.*/inputs.sha256 target/split-bench/run.*/inputs.sha256
  cd "$base"
  "$PYTHON" -B reference/freeze_split.py "$result/recheck.tar"
  cmp "$result/source.tar" "$result/recheck.tar"
  echo "Frozen rehearsal passed. Source archive unchanged. No native speed estimate."
} 2>&1 | tee "$result/acceptance.log"
