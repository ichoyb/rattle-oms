#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if [[ $# -gt 1 || ( $# -eq 1 && "$1" != --all-local ) ]]; then
  echo "usage: $0 [--all-local]" >&2
  exit 2
fi
rustc --version
"${PYTHON:-python3}" --version
"${PYTHON:-python3}" -B -u reference/verify_split.py
if [[ $# -gt 0 ]]; then
  ./scripts/verify_antt.sh
  ./scripts/verify_upstream.sh
  ./scripts/verify_rattle_runtime.sh
  echo "All local SPLIT checks completed. No Rattle verdict requested."
fi
