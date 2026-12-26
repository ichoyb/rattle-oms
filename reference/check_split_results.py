"""Reject truncated, mixed, or mislabeled benchmark evidence before accepting the run."""

import itertools
import json
from pathlib import Path
import sys

import inspect_split
from measure_split import LOCK, PROFILES, check_proof, require, sha, summary


def audit(root, mode):
    results = root / "results.jsonl"
    rows = iter(json.loads(line) for line in results.read_text().splitlines())
    meta = next(rows)
    variants = ("rust-safe", "rust-unsafe-unchecked", "rattle-proved-o3")
    order = list(itertools.permutations(variants))
    require(meta["event"] == "environment" and meta["mode"] == mode, "Unexpected mode")
    require(meta["order"] == [list(p) for p in order] and meta["rounds"] == 20, "Schedule changed")
    lock = json.loads(LOCK.read_text())
    binary = root / "optimized/split_replay/split_bench"
    check_proof(binary)
    inspect_split.verify(root)
    paths = [LOCK, root / "inputs.sha256", root / "machine-code.json", root / "safe", root / "unchecked", binary,
             *(root / "data" / f"{key}.bin" for key in lock)]
    require(meta["hashes"] == {p.name: sha(p) for p in paths}, "Evidence hash mismatch")
    for profile, expected in lock.items():
        require(meta["hashes"][profile + ".bin"] == expected["input_sha256"], "Wrong workload")
        require(next(rows) == dict(event="verified", profile=profile, **expected,
                                  invalid_per_binary=14 if profile == "original" else 0), "Wrong oracle")
    for profile in PROFILES:
        values = {v: [] for v in variants}
        for i, sequence in enumerate(order):
            for j, variant in enumerate(sequence):
                row = next(rows)
                times = row["batch_ns"]
                require(len(times) == 20 and all(type(t) is int and t > 0 for t in [row["warmup_ns"], *times]),
                        "Invalid batch duration")
                ordered = sorted(times)
                require(row == dict(event="batch", process_median_ns=(ordered[9] + ordered[10]) / 2,
                                    profile=profile, variant=variant, sequence=i, position=j,
                                    warmup_ns=row["warmup_ns"], batch_ns=times, step_acc=lock[profile]["step_acc"]),
                        "Wrong batch order or accumulator")
                values[variant].extend(times)
        if mode == "native":
            for name, times in values.items():
                require(next(rows) == dict(event="batch_summary", profile=profile, variant=name,
                                          **summary(times, lock[profile]["records"])), "Bad summary")
    require(next(rows) == dict(event="complete", mode=mode, samples_per_variant_per_profile=120)
            and list(rows) == [], "Incomplete evidence")
    processes = len(PROFILES) * len(order) * len(variants)
    print(f"Validated {processes} process medians, {processes} warmups and {processes * 20} measured batches.", mode)
    print("results.jsonl SHA256", sha(results))


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("--native", "--rehearse"):
        raise SystemExit("usage: check_split_results.py RUN_DIR (--native | --rehearse)")
    audit(Path(sys.argv[1]), "native" if sys.argv[2] == "--native" else "rehearsal-only")
