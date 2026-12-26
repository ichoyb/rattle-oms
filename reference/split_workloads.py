"""Deterministic, synthetic tag-13 benchmarks. Generation and the oracle run outside timing."""

import hashlib
import json
from pathlib import Path
import struct
import sys

import verify_replay as replay

LOCK = Path(__file__).with_name("split_workloads.json")
PAIRS = {"ordinary_constrained": "ordinary", "fanout_constrained": "fanout"}
PROFILES = ("ordinary", "ordinary_constrained", "fanout", "fanout_constrained", "denied", "boundary")


def requests(profile):
    if profile in PAIRS:
        for qty, cap, display, tif, precision in requests(PAIRS[profile]):
            n, remainder = divmod(qty - 1, cap)
            # The largest feasible floor can only bind when it exceeds the original last slice.
            floor = qty // (n + 1)
            if n and floor > remainder + 1:
                display = floor
            yield qty, cap, display, tif, precision
        return
    # Each family is sized by work. Even the boundary batch emits about two million slices.
    count = {"ordinary": 200000, "fanout": 16384, "denied": 200000, "boundary": 1024}[profile]
    state = replay.SEED
    for i in range(count):
        state = (6364136223846793005 * state + 1442695040888963407) & replay.MASK
        cap = 10 + (state >> 24) % 991
        if profile in ("ordinary", "fanout"):
            n = 1 + (state >> 8) % 8 if profile == "ordinary" else 64 + (state >> 8) % 129
            yield (cap * (n - 1) + 1 + state % cap, cap, 1, i % 2, 0)
        elif profile == "denied":
            yield ((0, cap, 0, 0, 1), (0, cap, 0, 0, 0), (cap + 1, cap, 0, 2, 0),
                   (cap * 4096 + 1, cap, 0, 0, 0), (cap + 1, cap, cap, 0, 0))[(state >> 32) % 5]
        else:
            yield (4096 * cap + i % 2, cap, cap, 0, 0)


def coverage(rows, trace):
    """Classify the oracle trace. The final slice has no reservation decision."""
    pos = strict = equal = excess = affected = accepted = 0
    for qty, cap, display, _, _ in rows:
        ok, n, total = struct.unpack_from("<3Q", trace, pos)
        pos += 24
        if not ok:
            continue
        if total != qty or not 1 <= n <= 4096:
            raise ValueError("Unexpected accepted trace header")
        high, low = min(cap or 1000, 1000), max(display, 1)
        accepted += 1
        before = strict
        values = struct.unpack_from(f"<{n}Q", trace, pos)
        pos += 8 * n
        for i, value in enumerate(values[:-1], 1):
            available = total - low * (n - i)
            if value != min(available, high) or value < low:
                raise ValueError("Oracle violates reservation rule")
            if available < high:
                strict += 1
            elif available == high:
                equal += 1
            else:
                excess += 1
            total -= value
        if values[-1] != total or not low <= total <= high:
            raise ValueError("Invalid final slice")
        affected += strict > before
    if pos + 8 != len(trace):
        raise ValueError("Unexpected trace length")
    return dict(affected_requests=affected, accepted_requests=accepted,
                nonfinal=strict + equal + excess, strict=strict, equal=equal, excess=excess)


def check_pair(base, paired, data):
    # Restore just the display word. The entire stream must then match the locked baseline.
    restored = bytearray(data)
    for offset in range(32 + 48, len(data), 64):
        struct.pack_into("<Q", restored, offset, 1)
    if hashlib.sha256(restored).hexdigest() != base["input_sha256"]:
        raise ValueError("Paired input changed outside display")
    # Canonical decisions include index, status, quantity and emitted count for each request.
    if base["denied"] or paired["denied"] or base["decision_digest"] != paired["decision_digest"]:
        raise ValueError("Paired decisions or counts changed")
    if (base["coverage"]["strict"] or not paired["coverage"]["strict"]
            or not paired["coverage"]["affected_requests"] or base["output_digest"] == paired["output_digest"]):
        raise ValueError("Pair does not exercise strict reservation")


def generate(directory):
    result = {}
    for name in ("original", *PROFILES):
        data, rows = replay.corpus() if name == "original" else replay.corpus(list(requests(name)))
        trace, decisions, outputs, acc, stats = replay.expected(rows)
        counts = {k: int(v) for k, v in (s.split("=") for s in stats.split())}
        result[name] = dict(records=len(rows), **counts, step_acc=acc,
                            input_sha256=hashlib.sha256(data).hexdigest(),
                            trace_sha256=hashlib.sha256(trace).hexdigest(),
                            decision_digest=decisions, output_digest=outputs)
        metrics = coverage(rows, trace)
        if (metrics["accepted_requests"] != counts["accepted"]
                or metrics["nonfinal"] != counts["slices_emitted"] - counts["accepted"]):
            raise ValueError("Wrong coverage denominator")
        result[name]["coverage"] = metrics
        if name in PAIRS:
            check_pair(result[PAIRS[name]], result[name], data)
        print(name, len(rows), stats, metrics, flush=True)
        (directory / (name + ".bin")).write_bytes(data)
    return result


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: split_workloads.py NEW_DIRECTORY")
    dest = Path(sys.argv[1])
    dest.mkdir()
    if generate(dest) != json.loads(LOCK.read_text()):
        raise SystemExit("Benchmark inputs or oracle changed. Review the workload lock.")
