import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from analyze_output import analyze, breakdown


class OutputAccountingTests(unittest.TestCase):
    def test_current_output_only_and_no_double_counting(self):
        items = [{"id": "a", "type": "message", "phase": "commentary"},
                 {"id": "b", "type": "function_call", "name": "update_plan"},
                 {"id": "c", "type": "reasoning"},
                 {"id": "d", "type": "message", "phase": "final_answer"}]
        raw = {"output_tokens_details": {"reasoning_tokens": 3},
               "attribution": {"items": {key: {"output_tokens": n} for key, n in
                                         zip(["a", "b", "c", "d", "past"], [5, 8, 3, 4, 100])}}}
        response = {"_output_items": items, "_usage": {"output_tokens": 22, "raw_usage": raw}}
        self.assertEqual(breakdown(response), {"commentary": 5, "tool.update_plan": 8,
                                               "reasoning": 3, "final_answer": 4, "unattributed": 2})
        response["_usage"]["output_tokens"] = 19
        with self.assertRaisesRegex(ValueError, "exceeds"):
            breakdown(response)
        items.append(items[0])
        with self.assertRaisesRegex(ValueError, "duplicate"):
            breakdown(response)

    def test_missing_attribution_is_not_missing_usage(self):
        self.assertEqual(breakdown({"_usage": {"output_tokens": 8}}), {"unattributed": 8})
        with self.assertRaises(ValueError):
            breakdown({})

    def test_records_must_reconcile_per_call(self):
        with tempfile.TemporaryDirectory() as tmp:
            cell = Path(tmp)
            (cell / "trajectory.json").write_text(json.dumps({
                "llm_calls": 2, "usage": [{"output_tokens": 3}, {"output_tokens": 4}]}))
            def capture(number, count):
                path = cell / f"response-{number:04d}.json"
                path.write_text(json.dumps({"_usage": {"output_tokens": count}}))
            capture(1, 3)
            with self.assertRaisesRegex(ValueError, "one captured"):
                analyze(cell)
            capture(2, 4)
            self.assertEqual(analyze(cell)["output_tokens"], 7)
            capture(1, 4)
            capture(2, 3)
            with self.assertRaisesRegex(ValueError, "disagrees"):
                analyze(cell)
