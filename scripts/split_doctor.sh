#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ $# == 0 || ( $# == 1 && $1 == --proof ) ]] || exit 2
py=${PYTHON:-python3}
"$py" -B -c 'import sys; print(sys.version); sys.exit(0 if sys.version_info >= (3, 9) else "Python 3.9+ required")'
rustc --version
cargo --version
cargo clippy --version
cargo fmt --version
if [[ $# == 0 ]]; then
  echo "Local test tools found. Use make fetch to populate Cargo."
  exit 0
fi
for tool in rustup git curl tar docker; do command -v "$tool"; done
[[ "$(rustc --version)" == 'rustc 1.99.1 '* ]] ||
  { echo 'Use the pinned Rust 1.99.1 toolchain for the full experiment.' >&2; exit 2; }
if [[ $(uname -s) == Linux ]]; then command -v ld.lld; fi
docker info --format 'Docker {{.Architecture}} CPUs={{.NCPU}} memory={{.MemTotal}}'
"$py" -B reference/split_environment.py
echo "Proof prerequisites found. make prepare checks the actual compiler and containers."
