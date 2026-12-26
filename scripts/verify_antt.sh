#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Keep the exact same predicates as the Rattle emitter. No generated code is checked here.
exec "${PYTHON:-python3}" -B -u - <<'PY'
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

from reference.split_environment import antt_root

root = antt_root()
checker = (root / "target/release/antt").resolve(strict=True)
print("Standalone AnTT arithmetic only. Checker SHA256:", hashlib.sha256(checker.read_bytes()).hexdigest())
with tempfile.TemporaryDirectory(prefix="oms-antt-") as directory:
    project = Path(directory)
    (project / "src").mkdir()
    (project / "antt-project.json").write_text(json.dumps({
        "name": "Slicing",
        "mounts": {"std": str(root / "lib"), "native": str(root / "lib/native")},
        "native-extensions": ["nat"],
    }))
    for name in ("rattle/specs/Split.antt", "rattle/arithmetic/Lib.antt"):
        source = Path(name)
        print(hashlib.sha256(source.read_bytes()).hexdigest(), name)
        (project / "src" / source.name).write_bytes(source.read_bytes())
    command = [checker, "check", "--no-cache", "src"]
    subprocess.run(command, cwd=project, check=True)
    lib = project / "src/Lib.antt"
    good = "pub example : sum (4 ∷ 3 ∷ 3 ∷ []) ≡ 10"
    original = lib.read_text()
    if original.count(good) != 1:
        raise AssertionError("Stale negative control")
    lib.write_text(original.replace(good, good.replace("4 ∷ 3", "4 ∷ 4")))
    print("Negative control: ask for 4 + 4 + 3 = 10")
    bad = subprocess.run(command, cwd=project, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    print(bad.stdout, end="")
    if (bad.returncode != 1 or "TypeMismatch: in `example`" not in bad.stdout
            or "Path ℕ 11 10" not in bad.stdout or "1 rejected, 0 with holes" not in bad.stdout):
        raise AssertionError(f"Unexpected result from the negative control: exit {bad.returncode}")
    print("Expected rejection confirmed (exit 1). No Rattle verdict tested.")
PY
