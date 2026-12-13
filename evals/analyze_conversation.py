"""Compare paired multi-turn LCA evals without counting earlier turns twice."""

import argparse
from collections import Counter
import json
from pathlib import Path

from analyze_output import tokens


def read(path):
    return json.loads(path.read_text())


def measure(trajectory):
    usage = trajectory["usage"]
    if not usage or len(usage) != trajectory["llm_calls"] or trajectory.get("compactions"):
        raise ValueError("incomplete usage or unaccounted compaction")
    events = [event for event in trajectory["events"] if event.get("result") is not None]
    if len(events) != trajectory["tool_calls"]:
        raise ValueError("tool completion count mismatch")
    totals = Counter(responses=len(usage), tools=len(events),
                     milliseconds=trajectory["elapsed_ms"], hints=int(bool(trajectory.get("note"))))
    for call in usage:
        if not call.get("cache_available"):
            raise ValueError("missing cache usage")
        prompt = tokens(call.get("prompt_tokens"))
        cached = tokens(call.get("cached_tokens"))
        if cached > prompt:
            raise ValueError("cache exceeds prompt")
        totals.update(input=prompt, cached=cached, uncached=prompt - cached,
                      output=tokens(call.get("output_tokens")))
    # Count observable action order only. A direct patch may still fail.
    if events and events[0]["name"] == "apply_patch":
        totals["patch_first_turns"] = 1
        if not events[0]["result"].get("is_error"):
            totals["patch_first_successes"] = 1
    for index, event in enumerate(events):
        name = event["name"]
        totals["tool." + name] += 1
        if name in {"grep", "read", "find", "ls"}:
            totals["inspections"] += 1
        if event["result"].get("is_error"):
            totals["errors"] += 1
            if name == "apply_patch" and index + 1 < len(events):
                retry = events[index + 1]
                path = event.get("args", {}).get("path")
                if (path and retry["name"] == name
                        and retry.get("args", {}).get("path") == path
                        and not retry["result"].get("is_error")):
                    totals["immediate_patch_recoveries"] += 1
    return totals


def conversation(directory):
    turns = sorted((p for p in directory.iterdir() if p.is_dir() and p.name.isdecimal()),
                   key=lambda p: int(p.name))
    if not turns:
        raise ValueError(f"no turns in {directory}")
    for index, turn in enumerate(turns, 1):
        if int(turn.name) != index:
            raise ValueError(f"missing turn {index} in {directory}")
        job = read(turn / "job.json")
        grade = read(turn / "grade.json")
        if not grade or grade != read(turn / "regrade.json"):
            raise ValueError(f"missing or inconsistent grade in {turn}")
        metrics = measure(read(turn / "trajectory.json"))
        metrics["failed_turns"] = int(not all(grade.values()))
        yield job, metrics


def compare(left, right):
    rows = []
    totals = [Counter(), Counter()]
    for i, (control, candidate) in enumerate(zip(conversation(left), conversation(right), strict=True), 1):
        if control[0] != candidate[0]:
            raise ValueError(f"unmatched request or workspace event at turn {i}")
        for total, (_, metrics) in zip(totals, (control, candidate)):
            total.update(metrics)
        rows.append({"turn": i, "base": control[1], "candidate": candidate[1]})
    delta = totals[1].copy()
    delta.subtract(totals[0])
    return {"turns": rows, "base": totals[0], "candidate": totals[1], "change": delta}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    print(json.dumps(compare(args.base, args.candidate), indent=2))
