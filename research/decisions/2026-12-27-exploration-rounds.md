# Exploration rounds and missing plan statuses

The [reach study](2026-12-27-named-context-reach.md) counted commands. This follow-up groups tool results by model request before the first edit, excluding the batch that contains that edit. The 59 historical editing turns came from only seven JSONL files. Shell command patterns are approximate and include pipelines and non-code tasks.

Only 7/59 turns had search immediately followed by a display round without another recognized search or inventory command. That missed the offline 10-turn threshold for investigating automatic search expansion. In 26 turns a search was followed by a round with both search and display. Counts overlap. There is no evidence that automatically adding a few lines to search results would eliminate that entire next request. Defer further expansion.

There were 33 standalone update_plan requests in 33 turns across four logs, 20 immediately before the first editing batch. Their median provider time was 7.53 s and median output 204 tokens. This is not recoverable time. Planning can materially affect subsequent changes and the current prompt already asks for batching when appropriate. If revisiting latency, test whether keeping plans visible but shortening their representation helps on realistic multi-file work.

## Compatibility fix

Across all 38 plan calls, four failed with an omitted third status. The raw output items and structured tool failures agree. See logs ending 770364-6d6cc55a at 4:2 and 10:4, and 1157054-ef3c4487 at 12:2 and 32:4. Each plan was in_progress, pending, missing. A single absent status discarded the entire checklist.

Normalize absent status to pending. This never marks a step started or completed. Keep the advertised schema unchanged and reject explicit invalid statuses. This is a deterministic input-handling fix, with no speed claim. A focused regression failed before the change. Replaying all recorded arguments in memory recovered the four plans and preserved rendered text, freshness and summary for all 34 successes. Checked 4,680 combinations of one to four steps using missing, three valid, unknown, blank, false and null values, including previous-plan retention on errors.

Offline analysis and compatibility checks are under `~/.local/state/lca/experiments/explore-1227/` including rounds.py, timing.py, status.py, contract.md, original.lua, cases.py and validate.lua. No live model runs.
