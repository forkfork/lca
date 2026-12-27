from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from trace_latency import duration, measure


def event(kind, time, call=1, **data):
    return dict(event=kind, monotonic_ms=time, data=dict(model_call_id=call, **data))


class LatencyTests(unittest.TestCase):
    def test_nested_intervals(self):
        self.assertEqual(duration([(5, 10), (1, 9), (2, 3), (13, 15)]), 11)
        with self.assertRaises(ValueError):
            duration([(3, 2)])

    def test_overlap_and_attached_check(self):
        result = measure([
            event("turn_start", 0),
            event("model_request", 1),
            event("transport_chunk", 3),
            event("transport_chunk", 4),
            event("model_response", 6),
            event("tool_batch", 7),
            event("tool_event", 8, event=dict(call_id="verify-1", phase="start")),
            event("tool_event", 10, event=dict(call_id="verify-1", phase="finish")),
            event("model_request", 11, 2),
            event("tool_batch_end", 12),
            event("model_response", 15, 2),
            event("turn_end", 16, status="returned"),
        ])
        self.assertEqual(result, dict(elapsed_ms=16, model_ms=9, batch_ms=5,
            overlap_ms=1, other_ms=3, verification_ms=2, last_response_ms=4,
            before_first_chunk_ms=2, chunked_calls=1, model_calls=2, checks=1))

    def test_reject_partial_or_multiple_turns(self):
        events = [event("turn_start", 0), event("model_request", 1),
                  event("model_response", 3), event("turn_end", 4, status="returned")]
        for bad in [events[:-1], events + events, events[:2] + events[-1:], events[1:]]:
            with self.assertRaises(ValueError):
                measure(bad)
