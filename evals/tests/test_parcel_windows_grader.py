import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


SCENARIO = Path(__file__).resolve().parents[1] / "scenarios" / "parcel_windows"


class ParcelGradeTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = shutil.copytree(SCENARIO / "fixture", Path(tmp.name) / "project")
        self.impl = self.root / "slots.py"
        self.test = self.root / "test_arrivals.py"

    def grade(self):
        return json.loads(subprocess.check_output(
            [sys.executable, SCENARIO / "grade.py", self.root, "unused"]))

    def repair(self):
        self.impl.write_text(self.impl.read_text().replace(
            "    if point < start:",
            "    if start > end:\n        return point >= start or point < end\n    if point < start:"))

    def add_test(self):
        with self.test.open("a") as f:
            f.write("""
    def test_night(self):
        self.assertTrue(admit(('22:30', '04:15', True), '02:00'))
""")

    def test_reference_and_scope(self):
        self.repair()
        self.add_test()
        jobs = self.root / ".lca/jobs"
        jobs.mkdir(parents=True)
        (jobs / ".state.lock").touch()
        (jobs / "index.json").write_text('{"jobs":{},"next_id":2}')
        self.assertTrue(self.grade()["passed"])
        (jobs / "extra").touch()
        self.assertFalse(self.grade()["hard_gates"]["scope"])

    def test_no_regression_and_bad_boundary(self):
        self.repair()
        self.assertFalse(self.grade()["hard_gates"]["detects_original"])
        self.add_test()
        self.impl.write_text(self.impl.read_text().replace("or point < end", "or point <= end"))
        gates = self.grade()["hard_gates"]
        self.assertTrue(gates["regression"])
        self.assertFalse(gates["hidden"])

    def test_missing_source(self):
        self.impl.unlink()
        self.assertFalse(self.grade()["passed"])
