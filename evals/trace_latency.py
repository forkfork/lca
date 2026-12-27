"""Account for wall time in complete single-turn LCA evaluation traces.

Model spans include transport and client work. The first chunk is a transport
event, not necessarily visible text. Verification is a subset of tool time.
"""
import argparse
import json
from collections import Counter
from pathlib import Path


def duration(spans):
    total = 0
    end = None
    for start, stop in sorted(spans):
        if stop < start:
            raise ValueError("negative interval")
        total += max(0, stop - max(start, end if end is not None else start))
        end = max(stop, end if end is not None else stop)
    return total


def measure(events):
    starts = {}
    spans = {"model": [], "batch": [], "verify": []}
    chunks = {}
    before = []
    start = stop = None
    last_call = None
    batched = set()
    for event in events:
        kind, data, now = event["event"], event["data"], event["monotonic_ms"]
        if kind == "turn_start":
            if start is not None:
                raise ValueError("expected one turn")
            start = now
        elif kind == "turn_end":
            if stop is not None or data["status"] != "returned":
                raise ValueError("expected one returned turn")
            stop = now
        call = data.get("model_call_id")
        if kind == "transport_chunk":
            chunks.setdefault(call, now)
        if kind in ("model_request", "model_response"):
            group, opening = "model", kind == "model_request"
        elif kind in ("tool_batch", "tool_batch_end"):
            group, opening = "batch", kind == "tool_batch"
            batched.add(call)
        elif kind == "tool_event":
            detail = data["event"]
            if not str(detail.get("call_id")).startswith("verify-"):
                continue
            if detail.get("phase") not in ("start", "finish"):
                continue
            group, opening = "verify", detail["phase"] == "start"
            call = detail["call_id"]
        else:
            continue
        key = group, call
        if opening:
            if key in starts:
                raise ValueError(f"duplicate start {key}")
            starts[key] = now
            continue
        if key not in starts:
            raise ValueError(f"missing start {key}")
        begin = starts.pop(key)
        spans[group].append((begin, now))
        if group == "model":
            last_call = call
            if call in chunks:
                first = chunks.pop(call)
                if not begin <= first <= now:
                    raise ValueError("chunk outside model span")
                before.append((begin, first))
    if starts or start is None or stop is None or stop < start or not spans["model"]:
        raise ValueError("incomplete turn")
    model, tools, checks = spans["model"], spans["batch"], spans["verify"]
    if any(a < start or b > stop for a, b in model + tools + checks):
        raise ValueError("interval outside turn")
    if duration(tools + checks) != duration(tools):
        raise ValueError("verification outside batch")
    combined = duration(model + tools)
    if last_call in batched:
        raise ValueError("last response issued tools")
    return dict(elapsed_ms=stop-start, model_ms=duration(model), batch_ms=duration(tools),
                overlap_ms=duration(model)+duration(tools)-combined,
                other_ms=stop-start-combined, verification_ms=duration(checks),
                last_response_ms=duration(model[-1:]), before_first_chunk_ms=duration(before),
                chunked_calls=len(before), model_calls=len(model), checks=len(checks))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("logs", nargs="+", type=Path)
    args = parser.parse_args()
    total = Counter()
    for path in args.logs:
        with path.open() as stream:
            result = measure(map(json.loads, stream))
        total.update(result)
        print(json.dumps(dict(path=str(path), **result)))
    print(json.dumps(dict(total=total)))
