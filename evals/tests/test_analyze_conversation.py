import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from analyze_conversation import compare, measure


def sample():
    return dict(llm_calls=1, tool_calls=1, elapsed_ms=30,
                usage=[dict(prompt_tokens=100, cached_tokens=80, output_tokens=5,
                            cache_available=True)],
                events=[dict(name="read", phase="start"),
                        dict(name="read", result={"is_error": False})])


class ConversationTests(unittest.TestCase):
    def test_patch_order_and_recovery(self):
        def patch(path, failed=False):
            return dict(name="apply_patch", args=dict(path=path), result=dict(is_error=failed))

        def metrics(*events):
            return measure(dict(sample(), events=events, tool_calls=len(events)))

        failed, success = patch("x", True), patch("x")
        retry = metrics(failed, success)
        self.assertEqual(retry["patch_first_turns"], 1)
        self.assertEqual(retry["patch_first_successes"], 0)
        self.assertEqual(retry["immediate_patch_recoveries"], 1)
        self.assertEqual(metrics(success)["patch_first_successes"], 1)
        read = dict(name="read", result=dict(is_error=False))
        for followup in [(read, success), (patch("y"),), (failed,), ()]:
            self.assertEqual(metrics(failed, *followup)["immediate_patch_recoveries"], 0)

    def test_accounting(self):
        metrics = measure(sample())
        self.assertEqual(metrics["uncached"], 20)
        self.assertEqual(metrics["inspections"], 1)
        self.assertEqual(metrics["tool.read"], 1)
        for change in [dict(llm_calls=2), dict(tool_calls=0), dict(compactions=1),
                       dict(usage=[dict(cache_available=False)])]:
            with self.assertRaises(ValueError):
                measure({**sample(), **change})

    def test_pairing_and_failures(self):
        with tempfile.TemporaryDirectory() as tmp:
            a, b = (Path(tmp) / name for name in ("a", "b"))
            for arm in (a, b):
                for i in (1, 2):
                    turn = arm / str(i)
                    turn.mkdir(parents=True)
                    (turn / "job.json").write_text(json.dumps(dict(prompt=str(i))))
                    data = sample()
                    if arm == b:
                        data["usage"][0]["prompt_tokens"] = 90
                    (turn / "trajectory.json").write_text(json.dumps(data))
                    for name in ("grade", "regrade"):
                        (turn / (name + ".json")).write_text(json.dumps(dict(hidden=i == 1)))
            report = compare(a, b)
            self.assertEqual(report["change"]["input"], -20)
            self.assertEqual(report["candidate"]["failed_turns"], 1)
            (b / "2/job.json").write_text('{"prompt":"other"}')
            with self.assertRaisesRegex(ValueError, "unmatched"):
                compare(a, b)
            (b / "2").rename(b / "3")
            with self.assertRaisesRegex(ValueError, "missing turn"):
                compare(a, b)
