"""Exercise the native audit beyond the outer SHA-256 integrity check."""

import copy
import json
from pathlib import Path
import shutil
import tempfile
import unittest

import audit_native as audit


class NativeEvidence(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.lock = json.loads(audit.LOCK.read_text())
        cls.hashes = audit.expected_hashes(audit.EVIDENCE, cls.lock)
        cls.rows = [json.loads(x) for x in (audit.EVIDENCE / "run-a.jsonl").read_text().splitlines()]

    def check_rows(self, rows):
        return audit.recompute(rows, self.lock, self.hashes)

    def test_bad_fields(self):
        for event, field, value, message in (
            ("environment", "mode", "rehearsal-only", "environment"),
            ("environment", "hashes", {}, "recorded hashes"),
            ("environment", "warmups_per_process", 0, "schedule"),
            ("verified", "accepted", -1, "oracle"),
            ("batch", "warmup_ns", 0, "timing"),
            ("batch", "batch_ns", [True] * 20, "timing"),
            ("batch", "process_median_ns", 0, "process record"),
            ("batch", "position", 2, "process record"),
            ("batch", "step_acc", 0, "process record"),
            ("batch_summary", "p50_ns", 1, "batch summary"),
            ("batch_summary", "p99_ns", 1, "batch summary"),
        ):
            with self.subTest(field=field):
                rows = copy.deepcopy(self.rows)
                next(r for r in rows if r["event"] == event)[field] = value
                with self.assertRaisesRegex(ValueError, message):
                    self.check_rows(rows)

    def test_truncation_or_extra_rows(self):
        for rows in (self.rows[:-1], self.rows + [self.rows[-1]]):
            with self.assertRaises(ValueError):
                self.check_rows(rows)

    def test_warmup_excluded(self):
        rows = copy.deepcopy(self.rows)
        next(r for r in rows if r["event"] == "batch")["warmup_ns"] = 10**15
        self.assertEqual(self.check_rows(rows), self.check_rows(self.rows))

    def test_cross_run_change(self):
        _, a = self.check_rows(self.rows)
        rows = (audit.EVIDENCE / "run-b.jsonl").read_text().splitlines()
        _, b = self.check_rows(list(map(json.loads, rows)))
        recorded = json.loads((audit.EVIDENCE / "comparison.json").read_text())["profiles"]
        recorded[0]["change_p50_pct"] += 1
        with self.assertRaisesRegex(ValueError, "cross-run"):
            audit.compare(a, b, recorded)

    def test_modified_index_and_data(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = shutil.copytree(audit.EVIDENCE, Path(tmp) / "evidence")
            (root / "run-a.jsonl").write_text("{}\n")
            with self.assertRaisesRegex(ValueError, "Changed file"):
                audit.check_files(root)
            (root / "SHA256SUMS").write_text("")
            with self.assertRaisesRegex(ValueError, "index changed"):
                audit.check_files(root)
