"""Mutate only disposable links and evidence copies after an otherwise successful audit."""

import copy
import json
from pathlib import Path
import shutil
import sys
import tempfile

from check_split_results import audit


def controls(root):
    rows = [json.loads(s) for s in (root / "results.jsonl").read_text().splitlines()]
    if rows[0]["mode"] != "rehearsal-only":
        raise ValueError("Run negative controls only on a rehearsal")
    first = next(i for i, row in enumerate(rows) if row["event"] == "batch")
    verified = next(i for i, row in enumerate(rows) if row.get("profile") == "ordinary_constrained")
    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        for name in ("data", "inputs.sha256", "safe", "unchecked", "optimized", "machine-code.json"):
            (tmp / name).symlink_to(root / name)
        shutil.copytree(root / "assembly", tmp / "assembly")

        def check(label, expected, changed):
            (tmp / "results.jsonl").write_text("".join(json.dumps(r) + "\n" for r in changed))
            try:
                audit(tmp, "rehearsal-only")
            except ValueError as failure:
                if expected not in str(failure):
                    raise
                print("Expected audit rejection", label, str(failure))
            else:
                raise AssertionError("Audit accepted " + label)

        for key in ("process_median_ns", "step_acc", "position"):
            changed = copy.deepcopy(rows)
            changed[first][key] += 1
            check(key, "Wrong batch", changed)
        changed = copy.deepcopy(rows)
        changed[verified]["coverage"]["strict"] = 0
        check("coverage", "Wrong oracle", changed)
        changed = copy.deepcopy(rows)
        changed[0]["mode"] = "native"
        check("native relabel", "Unexpected mode", changed)
        check("missing process", "Wrong batch", rows[:first] + rows[first + 1:])
        with (tmp / "assembly/safe.asm").open("a") as stream:
            stream.write("changed\n")
        check("machine code", "Disassembly or binary changed", rows)


if __name__ == "__main__":
    controls(Path(sys.argv[1]).resolve())
