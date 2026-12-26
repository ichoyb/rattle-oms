"""Check the measured programs, then sample whole batches on one Linux CPU."""

import hashlib
import itertools
import json
import math
import os
from pathlib import Path
import platform
import re
import sys
from statistics import median
import tempfile
import time

from split_workloads import LOCK, PROFILES
from verify_replay import invoke, malformed


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def report(event, **values):
    print(json.dumps(dict(event=event, **values), sort_keys=True), flush=True)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def environment(native, cpu):
    require(platform.system() == "Linux" and platform.machine() == "x86_64", "Linux x86-64 required")
    allowed = sorted(os.sched_getaffinity(0))
    if cpu == "auto" and not native:
        cpu = allowed[0]
    cpu = int(cpu)
    require(cpu in allowed, f"CPU {cpu} unavailable")
    os.sched_setaffinity(0, {cpu})
    require(os.sched_getaffinity(0) == {cpu}, "Affinity failed")
    for block in Path("/proc/cpuinfo").read_text().split("\n\n"):
        info = dict(tuple(s.strip() for s in line.split(":", 1)) for line in block.splitlines() if ":" in line)
        if info.get("processor") == str(cpu):
            break
    require(info.get("processor") == str(cpu), "Missing CPU information")
    flags = info["flags"].split()
    require("avx2" in flags, "AVX2 unavailable")
    if native:
        require("VirtualApple" not in str(info) and "linuxkit" not in platform.release(),
                "Emulated Docker Desktop is not native")
        require(set("avx avx2 bmi1 bmi2 f16c fma movbe xsave cx16 lahf_lm popcnt sse4_1 sse4_2 ssse3".split()) <= set(flags)
                and ("abm" in flags or "lzcnt" in flags), "Check x86-64-v3 support")

    def optional(name):
        try:
            return Path(name).read_text().strip()
        except (FileNotFoundError, PermissionError):
            return None

    base = f"/sys/devices/system/cpu/cpu{cpu}"
    return dict(cpu=cpu, allowed=allowed, model=info.get("model name"), flags=flags, cpu_mhz=info.get("cpu MHz"),
                governor=optional(base + "/cpufreq/scaling_governor"),
                siblings=optional(base + "/topology/thread_siblings_list"),
                instance=optional("/sys/class/dmi/id/product_name"), kernel=platform.release(),
                os=optional("/etc/os-release"), python=platform.python_version(),
                memory=Path("/proc/meminfo").read_text().splitlines()[0],
                mode="native" if native else "rehearsal-only")


def check_proof(binary):
    require(binary.stat().st_size and binary.with_suffix(".theorem").stat().st_size
            and not binary.with_suffix(".verdict.axioms").exists()
            and binary.read_bytes() == binary.with_suffix(".verdict").read_bytes(),
            "Missing proof or ELF/verdict mismatch")


def validate(name, binary, path, expected, negative=False):
    is_rattle = name == "rattle-proved-o3"
    data = path.read_bytes()
    if is_rattle:
        trace = invoke([binary], data)
        require(hashlib.sha256(trace).hexdigest() == expected["trace_sha256"], "Rattle trace changed")
    else:
        fields = invoke([binary, "verify-split", "--input", path]).decode().splitlines()
        keys = ["decision_digest", "output_digest", "input_sha256"]
        for item in [f"variant={name}", f"kind=Slicing records={expected['records']}",
                     f"step_acc=0x{expected['step_acc']:016x}",
                     "accepted={accepted} denied={denied} slices_emitted={slices_emitted}".format(**expected),
                     *(f"{k}={expected[k]}" for k in keys)]:
            require(fields.count(item) == 1, f"{name} mismatch: {item}")
    if negative:
        with tempfile.TemporaryDirectory() as folder:
            bad = Path(folder) / "bad.bin"
            for payload, rust_error, rt_error in malformed(data):
                if is_rattle:
                    invoke([binary, "1"], payload, "invalid SPLIT input: " + rt_error, expected_exit=2)
                else:
                    bad.write_bytes(payload)
                    invoke([binary, "bench-split", "--input", bad, "--iters", "1"], failure=rust_error)


def parse_rows(raw, rounds, acc):
    lines = raw.decode("ascii").splitlines()
    require(len(lines) == rounds + 1, "Unexpected sample count")
    for i, line in enumerate(lines):
        require(re.fullmatch(rf"{i} {acc} [1-9][0-9]*", line), "Invalid row or accumulator: " + line)
    return [int(line.split()[2]) for line in lines]


def sample(name, binary, path, rounds, acc):
    if name == "rattle-proved-o3":
        raw = invoke([binary, str(rounds)], path.read_bytes())
    else:
        raw = invoke([binary, "bench-split", "--input", path, "--iters", str(rounds)])
    return parse_rows(raw, rounds, acc)


def summary(batch, requests):
    ordered = sorted(batch)

    def percentile(p):
        return ordered[math.ceil(len(ordered) * p / 100) - 1]

    return dict(samples=len(batch), min_ns=ordered[0], max_ns=ordered[-1],
                p50_ns=percentile(50), p95_ns=percentile(95), p99_ns=percentile(99),
                requests_per_second=1e9 * requests * len(batch) / sum(batch))


def run(root, native, cpu):
    meta = environment(native, cpu)
    binaries = {"rust-safe": root / "safe", "rust-unsafe-unchecked": root / "unchecked",
                "rattle-proved-o3": root / "optimized/split_replay/split_bench"}
    check_proof(binaries["rattle-proved-o3"])
    oracle = json.loads(LOCK.read_text())
    require(set(oracle) == {"original", *PROFILES}, "Workload list changed")
    rounds = 20
    orders = list(itertools.permutations(binaries))
    files = [*binaries.values(), LOCK, root / "inputs.sha256", root / "machine-code.json",
             *(root / "data" / f"{key}.bin" for key in oracle)]
    hashes = {f.name: sha(f) for f in files}
    report("environment", **meta, hashes=hashes, started_ns=time.time_ns(), rounds=rounds,
           order=orders, warmups_per_process=1)
    for profile, expected in oracle.items():
        path = root / "data" / f"{profile}.bin"
        require(sha(path) == expected["input_sha256"], "Input drift: " + profile)
        for name, binary in binaries.items():
            validate(name, binary, path, expected, profile == "original")
            sample(name, binary, path, 1, expected["step_acc"])
        report("verified", profile=profile, **expected, invalid_per_binary=14 if profile == "original" else 0)
    for profile in PROFILES:
        path = root / "data" / f"{profile}.bin"
        entry = oracle[profile]
        batches = {name: [] for name in binaries}
        for sequence, order in enumerate(orders):
            for position, name in enumerate(order):
                values = sample(name, binaries[name], path, rounds, entry["step_acc"])
                report("batch", profile=profile, variant=name, sequence=sequence, position=position,
                       warmup_ns=values[0], batch_ns=values[1:], step_acc=entry["step_acc"],
                       process_median_ns=median(values[1:]))
                batches[name].extend(values[1:])
        for name, values in batches.items():
            require(len(values) == len(orders) * rounds, "Incomplete run")
            if native:
                report("batch_summary", profile=profile, variant=name, **summary(values, entry["records"]))
    require(hashes == {f.name: sha(f) for f in files}, "Input or program changed during measurement")
    check_proof(binaries["rattle-proved-o3"])
    report("complete", mode=meta["mode"], samples_per_variant_per_profile=len(orders) * rounds)


if __name__ == "__main__":
    if len(sys.argv) != 4 or sys.argv[2] not in ("--native", "--rehearse"):
        raise SystemExit("usage: measure_split.py ROOT (--native CPU | --rehearse auto)")
    run(Path(sys.argv[1]).resolve(), sys.argv[2] == "--native", sys.argv[3])
