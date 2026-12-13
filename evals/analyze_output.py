"""Account for generated tokens by purpose in captured LCA eval cells."""
from __future__ import annotations

import argparse
from collections import Counter
import json
from pathlib import Path


def tokens(value):
    if type(value) is not int or value < 0:
        raise ValueError("missing or invalid provider token count")
    return value


def breakdown(response):
    """Use only current output items. Attribution also contains prior input items."""
    usage = response.get("_usage") or {}
    total = tokens(usage.get("output_tokens"))
    raw = usage.get("raw_usage") or {}
    details = raw.get("output_tokens_details") or {}
    attribution = (raw.get("attribution") or {}).get("items") or {}
    counts = Counter()
    if "reasoning_tokens" in details:
        counts["reasoning"] = tokens(details["reasoning_tokens"])
    seen = set()
    for item in response.get("_output_items") or []:
        key = item.get("id")
        if not key or key not in attribution:
            continue
        if key in seen:
            raise ValueError("duplicate output item ID")
        seen.add(key)
        kind = item.get("type")
        if kind == "function_call":
            label = "tool." + item["name"]
        elif kind == "message" and item.get("phase") in ("commentary", "final_answer"):
            label = item["phase"]
        else:
            # Reasoning is already counted from usage details, when present.
            continue
        count = attribution[key].get("output_tokens")
        if count is not None:
            counts[label] += tokens(count)
    remainder = total - sum(counts.values())
    if remainder < 0:
        raise ValueError("item attribution exceeds reported output")
    counts["unattributed"] = remainder
    return counts


def analyze(cell):
    trajectory = json.loads((cell / "trajectory.json").read_text())
    rounds = tokens(trajectory.get("llm_calls"))
    if not rounds or len(list(cell.glob("response-*.json"))) != rounds:
        raise ValueError("expected one captured response per model call")
    usage = trajectory.get("usage") or []
    if len(usage) != rounds:
        raise ValueError("incomplete per-call usage")
    totals = Counter()
    calls = []
    for number, record in enumerate(usage, 1):
        response = json.loads((cell / f"response-{number:04d}.json").read_text())
        counts = breakdown(response)
        if sum(counts.values()) != tokens(record.get("output_tokens")):
            raise ValueError(f"response {number} disagrees with trajectory usage")
        calls.append(dict(counts))
        totals.update(counts)
    # Checkpoints may predate the first task call or interrupt it. Don't
    # imply chronological order by appending them to the task response list.
    for checkpoint in trajectory.get("checkpoint_usage") or []:
        totals["checkpoint"] += tokens(checkpoint.get("output_tokens"))
    return {"cell": str(cell), "output_tokens": sum(totals.values()),
            "by_purpose": dict(totals), "calls": calls}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cells", type=Path, nargs="+")
    args = parser.parse_args()
    reports = []
    for cell in args.cells:
        try:
            reports.append(analyze(cell))
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
            parser.error(f"{cell}: {error}")
    print(json.dumps(reports, indent=2))


if __name__ == "__main__":
    main()
