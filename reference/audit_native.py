"""Recompute the compact, historical native report without executing any binaries."""

import itertools
import json
from pathlib import Path
from statistics import median

import inspect_split
from measure_split import LOCK, PROFILES, require, sha

EVIDENCE = Path(__file__).resolve().parents[1] / "spec/evidence/split-bench-native"
INDEX = "792c0522a1b150ac123c912bb38672101bfe55824593e7c448816fb4edda7d85"
VARIANTS = ("rust-safe", "rust-unsafe-unchecked", "rattle-proved-o3")


def check_files(root):
    index = root / "SHA256SUMS"
    require(sha(index) == INDEX, "Native index changed")
    for line in index.read_text().splitlines():
        digest, name = line.split("  ", 1)
        path = root / name
        require(path.is_file() and not path.is_symlink() and sha(path) == digest, f"Changed file: {name}")


def expected_hashes(root, lock):
    report = json.loads((root / "machine-code.json").read_text())
    require(set(report["functions"]) == set(inspect_split.TARGETS), "Wrong assembly targets")
    hashes = {p.name: sha(p) for p in (LOCK, root / "machine-code.json", root / "inputs.sha256")}
    for file, symbol in inspect_split.TARGETS.items():
        name = Path(file).name
        code = (root / "assembly" / (name + ".asm")).read_text()
        entry = report["functions"][file]
        hashes[name] = entry["elf_sha256"]
        require(symbol in code.splitlines()[0] and entry == dict(
            elf_sha256=hashes[name], **inspect_split.describe(code)), "Assembly mismatch")
    for key, item in lock.items():
        hashes[key + ".bin"] = item["input_sha256"]
    return hashes


def recompute(rows, lock, hashes):
    events = iter(rows)

    def read(kind):
        row = next(events, None)
        require(isinstance(row, dict) and row.get("event") == kind, f"Expected {kind}")
        return row

    meta = read("environment")
    orders = list(itertools.permutations(VARIANTS))
    require(meta["mode"] == "native" and meta["cpu"] == 1 and meta["siblings"] == "1,5"
            and meta["instance"] == "c7i.2xlarge" and meta["cpu"] in meta["allowed"]
            and "avx2" in meta["flags"], "Unexpected native environment")
    require(meta["order"] == list(map(list, orders)) and meta["rounds"] == 20
            and meta["warmups_per_process"] == 1, "Wrong schedule")
    require(meta["hashes"] == hashes, "Wrong recorded hashes")
    for key, expected in lock.items():
        require(read("verified") == dict(event="verified", profile=key, **expected,
                                         invalid_per_binary=14 if key == "original" else 0), "Wrong oracle")
    results = {}
    for profile in PROFILES:
        times = {v: [] for v in VARIANTS}
        medians = {v: [] for v in VARIANTS}
        for i, order in enumerate(orders):
            for j, v in enumerate(order):
                row = read("batch")
                batch = row["batch_ns"]
                warmup = row["warmup_ns"]
                require(len(batch) == 20 and all(type(t) is int and t > 0 for t in [warmup, *batch]),
                        "Invalid timing")
                m = median(batch)
                require(row == dict(event="batch", sequence=i, position=j, variant=v, profile=profile,
                                    warmup_ns=warmup, batch_ns=batch, process_median_ns=m,
                                    step_acc=lock[profile]["step_acc"]), "Wrong process record")
                medians[v].append(m)
                times[v].extend(batch)
        for v in VARIANTS:
            t = sorted(times[v])
            # Nearest rank for 120 observations. The warmups never enter this array.
            stats = dict(event="batch_summary", profile=profile, variant=v, samples=120,
                         min_ns=t[0], max_ns=t[-1], p50_ns=t[59], p95_ns=t[113], p99_ns=t[118],
                         requests_per_second=1e9 * lock[profile]["records"] * len(t) / sum(t))
            require(read("batch_summary") == stats, "Wrong batch summary")
            results[profile, v] = dict(**stats, process_medians_ns=medians[v],
                                       median_of_process_medians_ns=median(medians[v]))
    require(read("complete") == dict(event="complete", mode="native", samples_per_variant_per_profile=120)
            and list(events) == [], "Invalid end of run")
    return meta, results


def compare(a, b, recorded):
    pairs = []
    for (profile, variant), first in a.items():
        second = b[profile, variant]
        pairs.append(dict(profile=profile, variant=variant, run_a=first, run_b=second,
                          change_p50_pct=100 * (second["p50_ns"] / first["p50_ns"] - 1)))
    require(pairs == recorded, "Wrong cross-run comparison")
    return pairs


def audit(root=EVIDENCE):
    check_files(root)
    lock = json.loads(LOCK.read_text())
    hashes = expected_hashes(root, lock)
    comparison = json.loads((root / "comparison.json").read_text())
    require(len(comparison["runs"]) == 2, "Expected two runs")
    runs = []
    for letter, index in zip("ab", comparison["runs"]):
        path = root / f"run-{letter}.jsonl"
        require(sha(path) == index["results_sha256"] and hashes["machine-code.json"] == index["code_sha256"],
                "Wrong run identity")
        runs.append(recompute(map(json.loads, path.read_text().splitlines()), lock, hashes))
    (meta_a, a), (meta_b, b) = runs
    require(meta_a["started_ns"] < meta_b["started_ns"], "Runs out of order")
    pairs = compare(a, b, comparison["profiles"])
    report = (root / "README.md").read_text().splitlines()
    processes = (root / "process-medians.md").read_text().splitlines()[2:]
    expected = []
    print("Batch p50 in ms, A / B: safe, unchecked, Rattle O3")
    for profile in PROFILES:
        row = [profile, format(lock[profile]["records"], ",")]
        for v in VARIANTS:
            first, second = a[profile, v], b[profile, v]
            row.append(f"{first['p50_ns']/1e6:.4f} / {second['p50_ns']/1e6:.4f}")
            for label, data in (("A", first), ("B", second)):
                fields = [profile, v, label, ", ".join(map(str, data["process_medians_ns"])),
                          *(str(data[key]) for key in ("p50_ns", "p95_ns", "p99_ns"))]
                expected.append("| " + " | ".join(fields) + " |")
        line = "| " + " | ".join(row) + " |"
        require(report.count(line) == 1, "Wrong published batch table")
        print(line)
    require(processes == expected, "Wrong published process medians")
    changes = [abs(p["change_p50_pct"]) for p in pairs]
    print(f"Absolute p50 change: median {median(changes):.3f}%, max {max(changes):.3f}%")
    print("Compact audit passed: 2 runs, 216 process medians, 4320 timed batches.")
    print("ELF, workload bytes, host activity and proof artifacts require the full archive.")


if __name__ == "__main__":
    audit()
