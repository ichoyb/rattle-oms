from pathlib import Path
import hashlib
import os
import tempfile
import unittest

from unittest.mock import patch

import inspect_split
import measure_split as bench
import split_environment as env
import split_workloads as workloads
import verify_replay as replay


class BenchControls(unittest.TestCase):
    def test_bad_sample(self):
        self.assertEqual(bench.parse_rows(b"0 23 11\n1 23 21\n", 1, 23), [11, 21])
        for sample in [b"0 23 11\n", b"0 22 11\n1 23 21\n", b"0 23 11\n1 22 21\n",
                       b"0 23 11\n1 23 0\n", b"0 23 11\n0 23 21\n"]:
            with self.assertRaises(ValueError):
                bench.parse_rows(sample, 1, 23)

    def test_proof_required(self):
        with tempfile.TemporaryDirectory() as temp:
            binary = Path(temp) / "program"
            binary.write_bytes(b"A")
            binary.with_suffix(".theorem").write_bytes(b"theorem")
            binary.with_suffix(".verdict").write_bytes(b"B")
            with self.assertRaises(ValueError):
                bench.check_proof(binary)
            binary.with_suffix(".verdict").write_bytes(b"A")
            binary.with_suffix(".verdict.axioms").touch()
            with self.assertRaises(ValueError):
                bench.check_proof(binary)

    def test_batch_units(self):
        stats = bench.summary(list(range(100, 0, -1)), 101)
        self.assertEqual((stats["p50_ns"], stats["p95_ns"], stats["p99_ns"]), (50, 95, 99))
        self.assertEqual(stats["requests_per_second"], 2e9)

    def test_reservation_coverage(self):
        # 10 lots, cap 4. Floors 1, 3, 4 yield 4/4/2, 4/3/3 and a denial.
        for floor, counters in [(1, (0, 0, 2)), (3, (1, 1, 0)), (4, (0, 0, 0))]:
            rows = [(10, 4, floor, 0, 0)]
            metrics = workloads.coverage(rows, replay.expected(rows)[0])
            self.assertEqual(tuple(metrics[k] for k in ("strict", "equal", "excess")), counters)
            self.assertEqual(metrics["affected_requests"], int(floor == 3))
            self.assertEqual(metrics["accepted_requests"], int(floor != 4))
        rows = [(12, 4, 4, 0, 0)]
        metrics = workloads.coverage(rows, replay.expected(rows)[0])
        self.assertEqual((metrics["equal"], metrics["strict"]), (2, 0))

    def test_pair_requires_same_work(self):
        def entry(row):
            data, rows = replay.corpus([row])
            trace, decisions, outputs, _, _ = replay.expected(rows)
            metrics = workloads.coverage(rows, trace)
            return data, dict(input_sha256=hashlib.sha256(data).hexdigest(),
                              decision_digest=decisions, output_digest=outputs,
                              denied=1 - metrics["accepted_requests"], coverage=metrics)

        _, base = entry((10, 4, 1, 0, 0))
        data, constrained = entry((10, 4, 3, 0, 0))
        workloads.check_pair(base, constrained, data)
        for row in [(10, 4, 1, 0, 0), (11, 4, 3, 0, 0), (10, 4, 4, 0, 0), (10, 4, 3, 1, 0)]:
            data, changed = entry(row)
            with self.assertRaises(ValueError):
                workloads.check_pair(base, changed, data)

    def test_volume_name(self):
        for value in ("unrelated", "oms-split-../data", "oms-split-x:/tmp"):
            with patch.dict(os.environ, SPLIT_BAZEL_VOLUME=value), self.assertRaises(SystemExit):
                env.bazel_volume()
        with patch.dict(os.environ, SPLIT_BAZEL_VOLUME="oms-split-new"):
            self.assertEqual(env.bazel_volume(), "oms-split-new")

    def test_limits(self):
        total = 16 * 1024**3
        self.assertEqual(env.limits(8, total, {}), ("6", "12g"))
        self.assertEqual(env.limits(4, total, {}), ("4", "12g"))
        self.assertEqual(env.limits(4, total, dict(SPLIT_DOCKER_CPUS="3", SPLIT_DOCKER_MEM="8192M")),
                         ("3", "8192m"))
        for cpu, memory in [("0", "12g"), ("5", "8g"), ("4", "17g"), ("4", "-1g"), ("2", "bad")]:
            with self.assertRaises(SystemExit):
                env.limits(4, total, dict(SPLIT_DOCKER_CPUS=cpu, SPLIT_DOCKER_MEM=memory))

    def test_antt_precedence(self):
        with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ):
            os.environ.pop("ANTT_ROOT", None)
            previous = Path.cwd()
            try:
                os.chdir(folder)
                cache = Path("target/split-tools/antt")
                source = Path("target/split-proof-16/upstream/antt")
                for root in (cache, source):
                    (root / "lib/native").mkdir(parents=True)
                    (root / "lib/src").mkdir()
                    binary = root / "target/release/antt"
                    binary.parent.mkdir(parents=True)
                    binary.touch(mode=0o755)
                    self.assertEqual(env.antt_root(), root.resolve())
                os.environ["ANTT_ROOT"] = str(cache)
                self.assertEqual(env.antt_root(), cache.resolve())
                os.environ["ANTT_ROOT"] = "missing"
                with self.assertRaises(SystemExit):
                    env.antt_root()
            finally:
                os.chdir(previous)

    def test_disassembly_rejects_missing_or_ambiguous_symbols(self):
        block = "00000001 <run_split>:\n  1: retq\n"
        self.assertEqual(inspect_split.extract(block, "run_split"), block)
        for bad in ("", block + block):
            with self.assertRaises(ValueError):
                inspect_split.extract(bad, "run_split")
