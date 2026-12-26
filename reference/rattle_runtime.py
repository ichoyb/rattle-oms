"""Run unproved SPLIT binaries on raw requests in an isolated x86-64 container."""

import os
import struct
import subprocess
import tempfile
from pathlib import Path

import verify_split as cases

ROOT = cases.ROOT / "rattle"
CACHE = cases.ROOT / "target/split-tools/rattle"
RATTLE = Path(os.environ.get("RATTLE_ROOT", CACHE if CACHE.exists() else cases.ROOT.parent / "rattle/rattle")).resolve()
COMPILER = Path(os.environ.get("RATTLE_COMPILER", RATTLE / "build/rattle")).resolve()
IMAGE = os.environ.get("RATTLE_IMAGE", "python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7")
ERRORS = {
    1: "InvalidConfig", 7: "InvalidQuantityPrecision", 8: "QuantityNotPositive",
    9: "QuantityNotMultipleOfIncrement", 10: "QuantityBelowMinimum",
    23: "InvalidScheduleParams", 24: "FokCannotSplit", 25: "ExceedsMaxSlices",
    26: "CannotSatisfyMinQty", 29: "OutputBufferTooSmall",
}
BUILD = """set -eu
sha256sum /compiler /src/*.rt >&2
/compiler build --unproved --crate-name probe --output /tmp/probe --library-crates core,os,access,heap,global,alloc,std \\
  core=/library/core/src/lib.rt os=/library/os/src/lib.rt,core \\
  access=/library/access/src/lib.rt,core,os heap=/library/heap/src/lib.rt,core,access,os \\
  global=/library/global/src/lib.rt,core alloc=/library/alloc/src/lib.rt,core,global \\
  std=/library/std/src/lib.rt,core,access,alloc,global,heap,os \\
  probe=/src/main.rt,core,std </dev/null >&2
sha256sum /tmp/probe >&2
exec /tmp/probe
"""


def execute(main, split=None, data=b""):
    mounts = [(COMPILER, "/compiler"), (RATTLE / "library", "/library"), (main, "/src/main.rt")]
    if split is not None:
        mounts.append((split, "/src/split.rt"))
    cmd = [
        "docker", "run", "--rm", "-i", "--pull=never", "--platform=linux/amd64",
        "--read-only", "--network=none", "--cap-drop=ALL", "--security-opt=no-new-privileges",
        "--user=65534:65534", "--cpus=3", "--memory=3g", "--pids-limit=128",
        "--tmpfs=/tmp:rw,exec,nosuid,size=512m", "--workdir=/tmp",
    ]
    for source, dest in mounts:
        cmd.extend(["-v", f"{source.resolve(strict=True)}:{dest}:ro"])
    cmd.extend(["--entrypoint=/bin/sh", IMAGE, "-ec", BUILD])
    return subprocess.run(cmd, input=data, stdout=subprocess.PIPE, check=True).stdout


def pack(order):
    return struct.pack(
        "<11Q", order.total, order.inc, order.minimum or 0, order.maximum or 0,
        order.cap or 0, order.display or 0, order.size_precision, order.qty_precision,
        ("Market", "Limit").index(order.kind), ("Gtc", "Ioc", "Fok").index(order.tif),
        int(order.maximum is not None) + 2 * int(order.cap is not None),
    )


def compare(src, rows):
    data = struct.pack("<Q", len(rows)) + b"".join(pack(o) for _, o, _ in rows)
    out = execute(ROOT / "runtime/src/main.rt", src, data)
    words = (w for w, in struct.iter_unpack("<Q", out))
    count = 0
    first = None
    for name, order, expected in rows:
        code = next(words)
        if code:
            actual = "ERR " + ERRORS[code]
        else:
            n = next(words)
            if not 1 <= n <= 4096:
                raise AssertionError(f"{name}: bad count {n}")
            quantities = [next(words) for _ in range(n)]
            actual = cases.describe(quantities)
            if (next(words), next(words)) != (0, cases.MAX):
                actual = "FAULT tail"
            count += n
        if actual != expected and first is None:
            first = name, order, expected, actual
    if next(words, None) is not None:
        raise AssertionError("unexpected trailing data")
    return first, count


def main():
    print("Rattle --unproved, runtime comparison only. Image:", IMAGE)
    answer = execute(ROOT / "split3/src/main.rt")
    if answer != b"4 3 3\n":
        raise AssertionError(answer)
    print("split3(10):", answer.decode().strip())
    fixed = list(cases.fixtures())
    rows = fixed + list(cases.exhaustive()) + list(cases.random_cases())
    print("Corpus SHA256:", cases.corpus_digest(rows))
    src = ROOT / "src/split.rt"
    mismatch, count = compare(src, rows)
    if mismatch:
        raise AssertionError(mismatch)
    plans = sum(reply.startswith("OK ") for _, _, reply in rows)
    print(f"{len(rows)} exact matches vs Python: {plans} plans, {count} slices, "
          f"{len(rows) - plans} denials, {plans} short-buffer and tail checks")
    print(", ".join(f"{name}: {reply}" for name, _, reply in fixed if name in ("ten", "eleven")))
    end = "out[idx] = remaining;"
    changes = [
        ("sum", "ten", end, end + " out[1] += 1;", "OK 4 4 3"),
        ("minimum", "ten", "remaining - reserved", "remaining - reserved / 2", "OK 4 4 2"),
        ("order", "ten", end, end + " let tmp = out[0]; out[0] = out[1]; out[1] = tmp;", "OK 3 4 3"),
        ("frame", "ten", end, end + " out[idx + 1] = 1;", "FAULT tail"),
        ("fok", "fok_multiple", "count > 1 && req.fok", "count > 3 && req.fok", "OK 4 3 3"),
    ]
    original = src.read_text()
    examples = {row[0]: row for row in fixed}
    with tempfile.TemporaryDirectory(prefix="oms-rt-") as temp:
        mutant = Path(temp) / "split.rt"
        for label, name, old, new, wrong in changes:
            if original.count(old) != 1:
                raise AssertionError("Stale mutation: " + label)
            mutant.write_text(original.replace(old, new))
            row = examples[name]
            bad, _ = compare(mutant, [row])
            if bad != (*row, wrong):
                raise AssertionError(f"Unexpected mutation result {label}: {bad}")
            print(f"Detected {label}: {name} expected [{row[2]}] observed [{bad[3]}]")


if __name__ == "__main__":
    main()
