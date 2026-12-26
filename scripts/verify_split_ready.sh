#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if [[ $# -gt 1 || ( $# -eq 1 && "$1" != --preflight ) ]]; then
  echo "usage: $0 [--preflight]" >&2
  exit 2
fi

export PYTHON=${PYTHON:-python3}
export CARGO_NET_OFFLINE=true RUSTUP_AUTO_INSTALL=0
export RATTLE_ROOT="$PWD/target/split-proof-16/upstream/rattle"
export RATTLE_COMPILER="$RATTLE_ROOT/build/rattle"
export RATTLE_IMAGE=python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7
mkdir -p target/split-ready
SPLIT_RESULT_DIR=$(mktemp -d "$PWD/target/split-ready/run.XXXXXXXX")
export SPLIT_RESULT_DIR
export SPLIT_STREAM="$SPLIT_RESULT_DIR/split.bin"
echo "Local evidence directory: $SPLIT_RESULT_DIR"

stage() {
  local rc=0
  printf '\n$ %s\n' "$*"
  "$@" || rc=$?
  echo "exit $rc"
  if [[ $rc != 0 ]]; then exit "$rc"; fi
}

{
  date -u '+%Y-%m-%dT%H:%M:%SZ'
  stage "$PYTHON" -B -u reference/preflight_split.py
  if [[ $# == 0 ]]; then
    stage ./scripts/verify_split.sh --all-local
    stage ./scripts/verify_split_replay.sh
    stage ./scripts/verify_rattle_docker.sh
    stage "$PYTHON" -B -u reference/preflight_split.py --recheck
    echo "SPLIT local acceptance passed. No native performance claim."
  fi
} 2>&1 | tee "$SPLIT_RESULT_DIR/run.log"
