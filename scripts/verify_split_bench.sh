#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

case "${1:-}" in
  --rehearse) [[ $# == 1 ]] || exit 2 ;;
  --native)
    [[ $# == 2 && "$2" =~ ^[0-9]+$ && "$(uname -sm)" == "Linux x86_64" ]] ||
      { echo "Native measurement requires Linux x86-64 and an explicit CPU number." >&2; exit 2; }
    ;;
  *) echo "usage: $0 --rehearse | --native CPU" >&2; exit 2 ;;
esac
mode=$1
cpu=${2:-auto}
export CARGO_NET_OFFLINE=true RUSTUP_AUTO_INSTALL=0
export PYTHON=${PYTHON:-python3}
export RATTLE_IMAGE=python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7
mkdir -p target/split-bench
result=$(mktemp -d "$PWD/target/split-bench/run.XXXXXXXX")
export SPLIT_RESULT_DIR="$result"
echo "Evidence: $result"
{
  date -u '+%Y-%m-%dT%H:%M:%SZ'
  echo "./scripts/verify_split_bench.sh $*"
  echo "Rattle flags: --define checked=off --nofetch --lockfile_mode=error -O3 --no-fallback"
  "$PYTHON" -B -u reference/preflight_split.py
  "$PYTHON" -B -m unittest discover -s reference -p test_split_bench.py -v
  "$PYTHON" -B -u reference/split_workloads.py "$result/data"
  export SPLIT_STREAM="$result/data/original.bin"
  ./scripts/verify_rattle_docker.sh bench

  target=x86_64-unknown-linux-musl
  export CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER=rust-lld
  export RUSTFLAGS="-C target-cpu=x86-64-v3"
  echo "RUSTFLAGS=$RUSTFLAGS linker=rust-lld"
  rustc -vV
  for variant in safe unchecked; do
    flags=(--locked --offline --release --target "$target" -p oms-cli --target-dir "$result/build-$variant")
    if [[ "$variant" == unchecked ]]; then flags+=(--features unsafe-unchecked); fi
    echo "cargo build ${flags[*]}"
    cargo build "${flags[@]}"
    cp "$result/build-$variant/$target/release/oms-cli" "$result/$variant"
  done
  "$PYTHON" -B reference/inspect_split.py "$result"
  if [[ "$mode" == --native ]]; then
    "$PYTHON" -B -u reference/measure_split.py "$result" "$mode" "$cpu" > "$result/results.jsonl"
  else
    docker run --rm --network=none --pull=never --platform=linux/amd64 --read-only \
      --cap-drop=ALL --security-opt=no-new-privileges --user=65534:65534 --memory=3g --cpus=2 \
      --tmpfs /tmp:rw,noexec,size=64m -v "$PWD/reference:/reference:ro" \
      -v "$result/machine-code.json:/bench/machine-code.json:ro" \
      -v "$result/safe:/bench/safe:ro" -v "$result/unchecked:/bench/unchecked:ro" \
      -v "$result/inputs.sha256:/bench/inputs.sha256:ro" -v "$result/data:/bench/data:ro" \
      -v "$result/optimized:/bench/optimized:ro" \
      --entrypoint python3 oms-split-bazel:bookworm -B -u /reference/measure_split.py /bench "$mode" "$cpu" \
      > "$result/results.jsonl"
  fi
  grep -E '"event": "(verified|complete)"' "$result/results.jsonl"
  "$PYTHON" -B reference/preflight_split.py --recheck
  "$PYTHON" -B reference/check_split_results.py "$result" "$mode"
  echo "SPLIT $mode completed. Batch durations only."
} 2>&1 | tee "$result/run.log"
