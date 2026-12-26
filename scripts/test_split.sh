#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
export CARGO_NET_OFFLINE=true RUSTUP_AUTO_INSTALL=0
py=${PYTHON:-python3}
echo "Rust formatting check"
cargo fmt --all -- --check
for mode in safe unchecked; do
  flags=(--offline --locked --workspace)
  if [[ "$mode" == unchecked ]]; then flags+=(--features oms-cli/unsafe-unchecked); fi
  echo "Rust tests and Clippy ($mode)"
  cargo test "${flags[@]}"
  cargo clippy "${flags[@]}" --all-targets -- -D warnings
done
./scripts/verify_split.sh
"$py" -B -m unittest discover -s reference -p 'test_*.py' -v
"$py" -B - <<'PY'
import subprocess
import sys
import tempfile
from pathlib import Path

with tempfile.TemporaryDirectory(prefix="split-inputs-") as tmp:
    subprocess.run([sys.executable, "-B", "reference/split_workloads.py", str(Path(tmp) / "data")], check=True)
PY
./scripts/verify_split_replay.sh
