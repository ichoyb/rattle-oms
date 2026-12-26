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
    checked = subprocess.run(command, cwd=project, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    print(checked.stdout, end="")
    checked.check_returncode()
    for module in ("Split", "Lib"):
        if not any(line.startswith(f"src/{module}.antt: ") and "0 rejected, 0 with holes" in line
                   for line in checked.stdout.splitlines()):
            raise AssertionError(f"Missing hole-free AnTT check for {module}")
    lib = project / "src/Lib.antt"
    original = lib.read_text()
    tests = (
        ("example", "4 ∷ 3 ∷ 3", "4 ∷ 4 ∷ 3", "Path ℕ 11 10"),
        ("exact_cap", "fewest 12 4 ≡ 3", "fewest 12 4 ≡ 4", "Path ℕ 3 4"),
        ("tight_floor", "sum (emit 3 4 10 3) ≡ 10", "sum (emit 3 4 10 3) ≡ 11", "Path ℕ 10 11"),
        ("shortfall", "3 * fewest 5 4 ≡ 6", "3 * fewest 5 4 ≡ 5", "Path ℕ 6 5"),
    )
    for name, good, false, mismatch in tests:
        marker = f"pub {name} : "
        lines = original.splitlines(keepends=True)
        targets = [i for i, line in enumerate(lines) if line.startswith(marker) and good in line]
        if len(targets) != 1:
            raise AssertionError(f"Stale negative control for {name}")
        lines[targets[0]] = lines[targets[0]].replace(good, false)
        lib.write_text("".join(lines))
        print(f"Negative control: {name} with {false}")
        bad = subprocess.run(command, cwd=project, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        print(bad.stdout, end="")
        if (bad.returncode != 1 or f"TypeMismatch: in `{name}`" not in bad.stdout
                or mismatch not in bad.stdout or "1 rejected, 0 with holes" not in bad.stdout):
            raise AssertionError(f"Unexpected result from {name}: exit {bad.returncode}")
        print(f"Expected rejection confirmed for {name} (exit 1). No Rattle verdict tested.")
PY
