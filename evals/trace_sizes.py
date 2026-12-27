"""Logical tool result bytes and their appearances in model request history."""
import argparse
from collections import Counter
import json


def sizes(events):
    names = {}
    counts, introduced, history = Counter(), Counter(), Counter()
    for event in events:
        data = event["data"]
        trace = event["trace_id"]
        if event["event"] == "tool_result":
            key = (data["name"], data["model_call_id"])
            names[trace, data["call_id"]] = key
            counts[key] += 1
            introduced[key] += len(data["model_message"].encode())
        elif event["event"] == "model_request":
            for message in data["messages"]:
                if message.get("tool_name"):
                    key = names.get((trace, message.get("native_call_id")),
                                    (message["tool_name"], "unmatched"))
                    history[key] += len(message["text"].encode())
    return counts, introduced, history


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("logs", nargs="+")
    parser.add_argument("--calls", action="store_true")
    args = parser.parse_args()
    print("results introduced_B history_B tool [model_call]")
    for path in args.logs:
        print(path)
        with open(path) as stream:
            columns = sizes(map(json.loads, stream))
        rows = {}
        for i, column in enumerate(columns):
            for key, value in column.items():
                rows.setdefault(key if args.calls else key[:1], [0]*3)[i] += value
        for key, values in sorted(rows.items(), key=lambda item: -item[1][2]):
            print(*values, *key)
