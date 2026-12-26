"""Deterministic SPLIT-only ROMS0001 oracle and process-level regression checks."""

import argparse
import hashlib
from pathlib import Path
import re
import struct
import subprocess
import tempfile

from split import Order, plan


SEED = 0x53504C4954
MASK = (1 << 64) - 1
TAG = 13
ERROR = {
    "InvalidQuantityPrecision": 7, "QuantityNotPositive": 8, "FokCannotSplit": 24,
    "ExceedsMaxSlices": 25, "CannotSatisfyMinQty": 26,
}
ROUNDS = 3


def orders():
    # In the frozen instrument display=3 supplies the example floor. Zero caps mean absent.
    yield from [
        (10, 4, 3, 0, 0), (11, 4, 3, 0, 0), (10, 4, 4, 0, 0),
        (4096, 1, 0, 0, 0), (4097, 1, 0, 0, 0), (4097, 1, 0, 2, 0),
        (0, 0, 0, 0, 1), (0, 0, 0, 0, 0), (MASK, 0, 0, 0, 0),
        (1, 0, MASK, 0, 0), (1001, 0, 0, 0, 0), (1000, MASK, 0, 2, 0),
    ]
    state = SEED
    for i in range(4096):
        state = (6364136223846793005 * state + 1442695040888963407) & MASK
        yield (1 + state % 8000, (0, 13, 79, 320, 999, 1000, 1201)[i % 7],
               (state >> 16) % 40, i % 3, int(i % 29 == 0))


def corpus(rows=None):
    if rows is None:
        rows = list(orders())
    data = bytearray(struct.pack("<8sB3xQQI", b"ROMS0001", 2, SEED, len(rows), 0))
    for i, (qty, cap, display, tif, precision) in enumerate(rows):
        data.extend(struct.pack("<6B2xIIQQqQQQ", TAG, i % 2, (i // 2) % 2, tif, 0,
                                precision, i, 0, 100 + i // 2, qty, 0, cap, display, 0))
    return bytes(data), rows


def mix(acc, word):
    x = ((acc + word) * 0x9E3779B97F4A7C15) & MASK
    return ((x << 27) | (x >> 37)) & MASK


def expected(rows):
    decision = hashlib.sha256()
    output = hashlib.sha256()
    trace = bytearray()
    accepted = slices = acc = 0
    for i, (qty, cap, display, tif, precision) in enumerate(rows):
        result = plan(Order(qty, minimum=1, maximum=1000, cap=cap or None, display=display or None,
                            qty_precision=precision, kind=("Market", "Limit")[(i // 2) % 2],
                            tif=("Gtc", "Ioc", "Fok")[tif]))
        if isinstance(result, str):
            kind, code, a, b, values = 0, 0, ERROR[result], 0, ()
        else:
            kind, code, a, b, values = 2, 1, len(result), qty, result
            accepted += 1
            slices += a
            output.update(struct.pack("<QBQ", i, kind, a))
            output.update(struct.pack(f"<{a}Q", *values))
        decision.update(struct.pack("<QBB4Q", i, TAG, kind, code, a, b, 0))
        trace.extend(struct.pack(f"<{3 + len(values)}Q", code, a, b, *values))
        for word in (i, TAG << 8 | kind, code, a, b, 0, *values):
            acc = mix(acc, word)
    trace.extend(struct.pack("<Q", acc))
    return (bytes(trace), decision.hexdigest(), output.hexdigest(), acc,
            f"accepted={accepted} denied={len(rows)-accepted} slices_emitted={slices}")


def malformed(data):
    def change(at, raw):
        return data[:at] + raw + data[at + len(raw):]

    # Require input-specific diagnostics. A crash or missing dependency must never pass.
    yield data[:20], "shorter than 32", "short header"
    yield change(0, b"X"), "invalid stream magic", "bad magic"
    yield change(8, b"\x01"), "nonempty Slicing", "unsupported stream kind"
    yield change(11, b"\x01"), "reserved bytes in stream header", "reserved header"
    yield change(20, b"\xff" * 8), "overflows byte length", "bad length"
    yield change(20, b"\0" * 8)[:32], "nonempty Slicing", "empty stream"
    yield data[:-1], "length mismatch", "bad length"
    yield data + b"\x00", "length mismatch", "bad length"
    yield change(32 + 64 + 6, b"\x01"), "reserved bytes in event record", "reserved record"
    yield change(32 + 64 + 16, b"\0" * 8), "non-monotonic timestamp", "timestamp decreased"
    yield change(32 + 64, b"\x0a"), "unsupported SPLIT tag", "unsupported tag"
    for field in (1, 2, 3):
        yield change(32 + field, b"\x03"), "invalid SPLIT enum", "invalid enum"


def invoke(cmd, payload=None, failure=None, expected_exit=1):
    result = subprocess.run(cmd, input=payload, capture_output=True, timeout=120)
    error = result.stderr.decode(errors="replace")
    if failure is not None:
        if result.returncode != expected_exit or result.stdout or failure not in error:
            raise AssertionError((cmd, failure, result.returncode, result.stdout[:80], error[:320]))
    elif result.returncode:
        raise AssertionError((cmd, result.returncode, error[:500]))
    return result.stdout


def check_rust(binary, name, path, data, rows, oracle):
    _, dec, out, acc, stats = oracle
    cmd = [binary, "verify-split", "--input"]
    lines = invoke([*cmd, path]).decode().splitlines()
    required = [f"variant={name}", f"input_sha256={hashlib.sha256(data).hexdigest()}",
                f"kind=Slicing records={len(rows)}", stats, f"decision_digest={dec}",
                f"output_digest={out}", f"step_acc=0x{acc:016x}"]
    if any(lines.count(item) != 1 for item in required):
        raise AssertionError((name, required, lines))
    with tempfile.TemporaryDirectory() as temp:
        bad = Path(temp) / "malformed.bin"
        for payload, reason, _ in malformed(data):
            bad.write_bytes(payload)
            invoke([*cmd, bad], failure=reason)
    timed = invoke([binary, "bench-split", "--input", path, "--iters", str(ROUNDS)]).decode().splitlines()
    if len(timed) != ROUNDS + 1 or any(not re.fullmatch(rf"{i} {acc} [1-9][0-9]*", row)
                                       for i, row in enumerate(timed)):
        raise AssertionError("Typed SPLIT benchmark disagrees with the oracle")
    final = next(s.split("=")[1] for s in lines if s.startswith("expected_acc="))
    smoke = invoke([binary, "bench", "--input", path, "--warmup", "1", "--iters", str(ROUNDS)])
    fields = dict(x.split("=", 1) for x in smoke.decode().split()[1:])
    if fields["acc"] != final or fields["variant"] != name or fields["iters"] != str(ROUNDS):
        raise AssertionError(smoke)
    print(f"{name}: verified both digests and step accumulator. Smoke OK, full Rust acc={final}")
    return [s for s in lines if not s.startswith("variant=")]


def check_rattle(binary, data, rows, oracle):
    verdict = binary.with_suffix(".verdict")
    if (not binary.stat().st_size or not binary.with_suffix(".theorem").stat().st_size
            or binary.with_suffix(".verdict.axioms").exists() or binary.read_bytes() != verdict.read_bytes()):
        raise AssertionError("Missing proof or binary/verdict mismatch")
    trace, dec, out, acc, _ = oracle
    actual = invoke([binary], data)
    if actual != trace:
        at = next((i for i, (a, b) in enumerate(zip(actual, trace)) if a != b), min(len(actual), len(trace)))
        raise AssertionError(f"Rattle trace differs at byte {at}, lengths {len(actual)}, {len(trace)}")
    # Reconstruct canonical digests from the binary output independently of the expected trace.
    decisions, outputs = hashlib.sha256(), hashlib.sha256()
    offset = 0
    for i in range(len(rows)):
        code, a, b = struct.unpack_from("<3Q", actual, offset)
        offset += 24
        decisions.update(struct.pack("<QBB4Q", i, TAG, 2 if code else 0, code, a, b, 0))
        if code:
            outputs.update(struct.pack("<QBQ", i, 2, a))
            outputs.update(actual[offset:offset + 8 * a])
            offset += 8 * a
    if (decisions.hexdigest(), outputs.hexdigest(), actual[offset:]) != (dec, out, struct.pack("<Q", acc)):
        raise AssertionError("Canonical Rattle digest or accumulator mismatch")
    for payload, _, reason in malformed(data):
        invoke([binary], payload, f"invalid SPLIT input: {reason}", expected_exit=2)
    runs = invoke([binary, str(ROUNDS)], data).decode().splitlines()
    if len(runs) != ROUNDS + 1:
        raise AssertionError(runs)
    for i, line in enumerate(runs):
        if not re.fullmatch(rf"{i} {acc} [1-9][0-9]*", line):
            raise AssertionError(line)
    print(f"Rattle: exact {len(actual)}-byte trace, both digests and all step accumulators match")


def main():
    args = argparse.ArgumentParser()
    args.add_argument("--input", type=Path, required=True)
    modes = args.add_mutually_exclusive_group(required=True)
    modes.add_argument("--generate", action="store_true")
    modes.add_argument("--rust", nargs=2, type=Path, metavar=("SAFE", "UNCHECKED"))
    modes.add_argument("--rattle", type=Path)
    options = args.parse_args()
    data, rows = corpus()
    if hashlib.sha256(data).hexdigest() != "b7be328c4da0b42cdceb5db2442a5ddc66d725972c2f54336b1dda1e7752d7ab":
        raise AssertionError("ROMS0001 generator drifted from the reviewed stream")
    if options.generate:
        options.input.write_bytes(data)
        print(f"Generated {len(rows)} tag-13 records, SHA256 {hashlib.sha256(data).hexdigest()}")
        return
    if options.input.read_bytes() != data:
        raise AssertionError("Input differs from frozen ROMS0001 corpus")
    oracle = expected(rows)
    _, dec, out, acc, stats = oracle
    if (dec, out, acc) != (
        "c1159b348084655be85e11e587d96788f4df990c0b6f454dea0d375869310a6a",
        "e4c3f10766ed49d06795aa3cfd4117115cafdc7e5af4bc7a4b53293dc9440b3f",
        0x88E1464A197E3D1F,
    ):
        raise AssertionError("Review changed SPLIT oracle digests before benchmarking")
    print(f"input_sha256={hashlib.sha256(data).hexdigest()} records={len(rows)} {stats}")
    print(f"decision_digest={dec}\noutput_digest={out}\nstep_acc=0x{acc:016x}")
    if options.rust:
        safe, unchecked = options.rust
        if check_rust(safe, "rust-safe", options.input, data, rows, oracle) != check_rust(
                unchecked, "rust-unsafe-unchecked", options.input, data, rows, oracle):
            raise AssertionError("Rust variants disagree")
    else:
        check_rattle(options.rattle.resolve(), data, rows, oracle)
    print(f"Rejected {len(list(malformed(data)))} malformed streams per binary. Smoke: 1 warmup + {ROUNDS} repetitions.")


if __name__ == "__main__":
    main()
