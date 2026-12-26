"""Offline SPLIT comparison, including compiled mutants in a temporary tree."""

import hashlib
import itertools
import random
import shutil
import subprocess
import tempfile
from dataclasses import astuple
from pathlib import Path

from split import Order, plan


ROOT = Path(__file__).resolve().parents[1]
CORE = ROOT / "rust/oms-core/src"
PROBE = ROOT / "rust/oms-cli/examples/split_probe.rs"
VECTORS = ROOT / "tests/vectors/split.tsv"
SEED = 0x53504C4954
MAX = (1 << 64) - 1


def encode(order):
    return "\t".join("-" if x is None else str(x) for x in astuple(order))


def describe(answer):
    if isinstance(answer, str):
        return "ERR " + answer
    return "OK " + " ".join(map(str, answer))


def checked(name, order, expected):
    actual = plan(order)
    if actual != expected:
        raise AssertionError(f"Python {name}: {order} expected {expected}, got {actual}")
    return name, order, describe(expected)


def fixtures():
    header, *rows = VECTORS.read_text().splitlines()
    if header.split() != ["name", *Order.__annotations__, "expected"] or not rows:
        raise ValueError("Unexpected or empty SPLIT fixture table")
    names = set()
    for row in rows:
        name, *fields, outcome = row.split("\t")
        if not name or name in names or len(fields) != 10:
            raise ValueError(f"Duplicate or malformed SPLIT fixture: {row}")
        names.add(name)
        args = [None if x == "-" else int(x) for x in fields[:8]]
        order = Order(*args, *fields[8:])
        expected = tuple(map(int, outcome.split(","))) if outcome[0].isdigit() else outcome
        yield checked(name, order, expected)
    yield checked("max_count", Order(4096, maximum=1), (1,) * 4096)


def compositions(total):
    # Each of the total - 1 gaps either starts a new slice or joins the previous one.
    for mask in range(1 << (total - 1)):
        cuts = [0] + [i for i in range(1, total) if mask & (1 << (i - 1))] + [total]
        yield tuple(b - a for a, b in zip(cuts, cuts[1:]))


def exhaustive():
    for units in range(1, 13):
        candidates = list(compositions(units))
        for lo, hi in itertools.combinations_with_replacement(range(1, 7), 2):
            valid = [v for v in candidates if min(v) >= lo and max(v) <= hi]
            for inc in (1, 2, 3):
                order = Order(units * inc, inc, lo * inc, hi * inc)
                if valid:
                    best = max(valid, key=lambda v: (-len(v), v))
                    expected = tuple(x * inc for x in best)
                else:
                    expected = "QuantityBelowMinimum" if units < lo else "CannotSatisfyMinQty"
                yield checked(f"grid-{units}-{lo}-{hi}-{inc}", order, expected)


def random_cases():
    rng = random.Random(SEED)
    for i in range(20_000):
        step = rng.choice([1, 2, 5, 100, rng.randint(1, MAX // 8192)])
        total = rng.randint(1, 4097) * step
        if i % 7 == 0:
            total = MAX - MAX % step
        if i % 11 == 0:
            total -= 1
        order = Order(
            total, step,
            rng.choice([None, rng.randint(1, 8 * step)]),
            rng.choice([None, rng.randint(1, 128 * step)]),
            rng.choice([None, rng.randint(0, 256 * step)]),
            rng.choice([None, rng.randint(0, 8 * step)]),
            2, rng.choice([0, 1, 2, 2, 3]),
            rng.choice(["Limit", "Market"]), rng.choice(["Gtc", "Ioc", "Fok"]),
        )
        yield f"seed-{SEED}-{i}", order, describe(plan(order))


def compile_probe(src, work, *, unchecked=False, unit_tests=False):
    rustc = ["rustc", "--edition=2024"]
    flags = ["--cfg", 'feature="unsafe-unchecked"'] if unchecked else []
    if unit_tests:
        tests = work / "split-tests"
        subprocess.run([*rustc, *flags, "--test", src / "lib.rs", "-o", tests], check=True)
        subprocess.run([tests, "split::tests::", "--test-threads=1"], check=True)
    library = work / "liboms_core.rlib"
    subprocess.run(
        [*rustc, *flags, "--crate-type=rlib", "--crate-name=oms_core", src / "lib.rs", "-o", library],
        check=True,
    )
    binary = work / "probe"
    subprocess.run([*rustc, "--extern", f"oms_core={library}", PROBE, "-o", binary], check=True)
    return binary


def run(binary, rows):
    payload = "".join(encode(order) + "\n" for _, order, _ in rows)
    result = subprocess.run([binary], input=payload, text=True, stdout=subprocess.PIPE, check=True)
    lines = result.stdout.splitlines()
    if len(lines) != len(rows):
        raise AssertionError(f"Expected {len(rows)} replies, got {len(lines)}")
    return lines


def first_mismatch(binary, rows):
    for (name, order, expected), actual in zip(rows, run(binary, rows)):
        if actual != expected:
            return name, order, expected, actual
    return None


def mutations(work, fixed):
    # Each change must compile, run, and produce its designated wrong answer.
    end = "        Ok(total_slices)"
    changes = [
        ("sum", "ten", end, "        out[1] += 1;\n" + end, "OK 4 4 3"),
        ("minimum", "ten", "remaining - reserved", "remaining - reserved / 2", "OK 4 4 2"),
        ("order", "ten", end, "        out.swap(0, 1);\n" + end, "OK 3 4 3"),
        ("frame", "ten", end, "        out[total_slices] = 1;\n" + end, "FAULT tail"),
        ("fok", "fok_multiple", "count > 1 && req.tif", "count > 3 && req.tif", "OK 4 3 3"),
    ]
    src = work / "src"
    shutil.copytree(CORE, src)
    original = (src / "split.rs").read_text()
    cases = {row[0]: row for row in fixed}
    for name, case, before, after, wrong in changes:
        if original.count(before) != 1:
            raise AssertionError(f"Stale mutation {name}: {before}")
        (src / "split.rs").write_text(original.replace(before, after))
        binary = compile_probe(src, work)
        row = cases[case]
        mismatch = first_mismatch(binary, [row])
        if mismatch != (*row, wrong):
            raise AssertionError(f"Unexpected mutation result {name}: {mismatch}")
        print(f"Detected {name}: {case} expected [{row[2]}] observed [{mismatch[3]}]")


def corpus_digest(rows):
    h = hashlib.sha256()
    for name, order, reply in rows:
        h.update(f"{name}\t{encode(order)}\t{reply}\n".encode())
    return h.hexdigest()


def main():
    fixed = list(fixtures())
    grid = list(exhaustive())
    sampled = list(random_cases())
    rows = fixed + grid + sampled
    fingerprint = corpus_digest(rows)
    print("Corpus SHA256:", fingerprint)
    if fingerprint != "adeaff83072a2810704508baa440241ec383d2b06df775f0ac030f3454a20115":
        raise AssertionError("SPLIT corpus changed. Review vectors, seed and oracle before updating the hash.")
    accepted = sum(reply.startswith("OK ") for _, _, reply in rows)
    print(f"Independent oracle: {len(fixed)} boundary cases, {len(grid)} exhaustive cases, "
          f"{len(sampled)} sampled (seed {SEED})")
    print(f"Expected: {accepted} plans and {len(rows) - accepted} denials")
    with tempfile.TemporaryDirectory(prefix="oms-split-") as temp:
        work = Path(temp)
        for variant in ("safe", "unsafe-unchecked"):
            binary = compile_probe(CORE, work, unchecked=variant == "unsafe-unchecked", unit_tests=True)
            mismatch = first_mismatch(binary, rows)
            if mismatch:
                name, order, expected, actual = mismatch
                raise AssertionError(f"{name} input={encode(order)} expected={expected} got={actual}")
            print(f"{variant}: {len(rows)} exact matches")
        mutations(work, fixed)
    print("Rust SPLIT checks passed (local kernel only).")


if __name__ == "__main__":
    main()
