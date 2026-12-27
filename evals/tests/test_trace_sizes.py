from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from trace_sizes import sizes


class TraceSizesTests(unittest.TestCase):
    def test_replay_and_trace_isolation(self):
        result = dict(event="tool_result", trace_id="a", data=dict(
            name="run", model_call_id="3:1", call_id="id", model_message="é"))
        request = dict(event="model_request", trace_id="a", data=dict(messages=[
            dict(text="ignore"), dict(tool_name="run", native_call_id="id", text="é")]))
        counts, fresh, history = sizes([
            result, request, request, dict(request, trace_id="b")])
        key = ("run", "3:1")
        self.assertEqual(counts, {key: 1})
        self.assertEqual(fresh, {key: 2})
        self.assertEqual(history, {key: 4, ("run", "unmatched"): 2})

    def test_unconsumed_result(self):
        result = dict(event="tool_result", trace_id="a", data=dict(
            name="read", model_call_id="1:1", call_id="id", model_message="abc"))
        self.assertEqual(sizes([result])[2], {})
