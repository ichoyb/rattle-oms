"""Compare a fixed subset with the real NautilusTrader Rust integration fixture."""

import argparse
import hashlib
import os
import subprocess
import tempfile
from pathlib import Path

import verify_split as cases

REV = "bfa6e5455c894e4245c638418c55aa827bfc5635"
SHA = "e7514236846537e0ae40e68319f4a3e354d32d89aa44e9daa4a555a1c1175090"
URL = "https://codeload.github.com/nautechsystems/nautilus_trader/tar.gz/" + REV
CACHE = cases.ROOT / "target/upstream"
PROBE = cases.ROOT / "reference/upstream_probe.rs"
SAMPLE = {
    "ten", "eleven", "infeasible", "child_cap", "venue_cap", "misaligned",
    "too_small", "fok_single", "fok_multiple", "uncapped",
}


def run():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fetch", action="store_true", help="allow public source and crate downloads")
    parser.add_argument("--archive", type=Path, default=CACHE / f"{REV}.tar.gz")
    args = parser.parse_args()
    CACHE.mkdir(parents=True, exist_ok=True)
    print("NautilusTrader", REV)
    with tempfile.TemporaryDirectory(dir=CACHE) as temp:
        work = Path(temp)
        archive = args.archive.resolve()
        if args.fetch and not archive.exists():
            download = work / "download"
            subprocess.run(["curl", "-fsSL", URL, "-o", download], check=True)
            if hashlib.sha256(download.read_bytes()).hexdigest() != SHA:
                raise ValueError("Upstream source hash mismatch")
            download.rename(archive)
        if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA:
            raise ValueError("Upstream source hash mismatch")
        print("Archive SHA256:", SHA)
        subprocess.run(["tar", "-xzf", archive, "-C", work], check=True)
        src = work / ("nautilus_trader-" + REV)
        test = src / "crates/trading/tests/integration/split.rs"
        with test.open("a") as module:
            module.write("\n" + PROBE.read_text())
        named = [row for row in cases.fixtures() if row[0] in SAMPLE]
        if len(named) != len(SAMPLE):
            raise AssertionError("Missing named case")
        rows = named + list(cases.exhaustive())
        print("Corpus SHA256:", cases.corpus_digest(rows))
        replies = cases.run(cases.compile_probe(cases.CORE, work), rows)
        inputs, outputs = work / "requests", work / "responses"
        with inputs.open("w") as f:
            for name, order, _ in rows:
                if order.display is not None or order.qty_precision or order.size_precision:
                    raise ValueError(f"Unsupported comparison domain: {order}")
                fields = cases.encode(order).split("\t")
                print(name, *fields[:5], *fields[8:], sep="\t", file=f)
        env = dict(os.environ, OMS_INPUT=str(inputs), OMS_OUTPUT=str(outputs),
                   CARGO_TARGET_DIR=str(CACHE / "build"), CARGO_PROFILE_TEST_DEBUG="0")
        env.setdefault("CARGO_BUILD_JOBS", "4")
        if (CACHE / "rustup").is_dir():
            env.setdefault("RUSTUP_HOME", str(CACHE / "rustup"))
        if not args.fetch:
            env["RUSTUP_AUTO_INSTALL"] = "0"

        def cargo(*args):
            subprocess.run(["cargo", *args], cwd=src, env=env, check=True)

        cargo("--version")
        if args.fetch:
            host = subprocess.check_output(["rustc", "-vV"], cwd=src, env=env, text=True)
            triple = next(line.split()[1] for line in host.splitlines() if line.startswith("host:"))
            cargo("fetch", "--locked", "--target", triple)
        cargo("test", "--quiet", "--locked", "--offline", "-p", "nautilus-trading",
              "--test", "integration", "split::oms_split_probe", "--", "--exact", "--test-threads=1")
        observed = outputs.read_text().splitlines()
        if len(observed) != len(rows):
            raise AssertionError(f"Expected {len(rows)} results, got {len(observed)}")
        plans = denials = differences = 0
        for (name, order, expected), local, line in zip(rows, replies, observed):
            key, answer, *reason = line.split("\t")
            if name != key or expected != local:
                raise AssertionError((name, key, expected, local))
            if name in SAMPLE:
                native = " ".join([answer, *reason])
                print(f"{name}: local [{local}] upstream [{native}]")
            if name == "uncapped" and local == "OK 17" and answer == "DENIED" and "set max_child_qty" in line:
                differences += 1
            elif local.startswith("ERR ") and answer == "DENIED":
                denials += 1
            elif local.startswith("OK ") and local == answer:
                plans += 1
            else:
                raise AssertionError(f"{name} {order}: local {local}, upstream {line}")
        if (plans, denials, differences) != (548, 217, 1):
            raise AssertionError(f"Upstream counts changed: {plans}, {denials}, {differences}")
        print(f"{len(rows)} comparisons: {plans} identical ordered plans, {denials} shared denials "
              f"(status only), {differences} known difference (uncapped)")


if __name__ == "__main__":
    run()
