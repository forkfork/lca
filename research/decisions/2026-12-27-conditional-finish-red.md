# Conditional completion with a preceding failure, 2026-12-27

**Drop this guard.** [Registration](../../evals/theories/frozen/finish_red_1227.json) follows the [timing screen](2026-12-27-conditional-finish.md). The original mock completed after unrelated edits. Require consecutive single-patch checks on different paths, matching command and verbose test names, a recognizable failure then a clean pass.

24 deterministic offline replays used the actual Lua loop, patches, commands and independent fixture graders with scripted provider replies. Each row covers Click and Requests. Counts are early completions out of two. A fallback invokes a scripted third response. It does not demonstrate recovery.

| Case | Original | Stricter | Required |
|---|---:|---:|---:|
| Complete fix | 2 | 2 | 2 |
| Partial fix | 2 | 2 | 0 |
| Unrelated edits | 2 | 0 | 0 |
| Different first command | 2 | 0 | 0 |
| Requested explanation missing | 2 | 2 | 0 |
| Final check fails | 0 | 0 | 0 |

Both arms ran two patches and two checks per replay, 48 tool executions each. Original used 26 scripted model calls, stricter used 30. No paid requests, meaningful token measurements or latency comparison. No installed changes.

Partial fixes passed scope and regression checks including detection of the original bug. Click used raw length and mishandled ANSI escapes. Requests handled bare flags but missed blank strings. Both failed hidden checks. For each task the final suite output matched the correct fix after normalizing duration. Explanation cases passed artifact grading but the response only reported an update and test result. Four unsafe completions remain in 12 scripted cases. This is a constructed challenge set, not a measured user failure rate.

The outstanding question is whether a normal final request catches these mistakes. A fresh paired continuation study should give the model the same partial edits and tool evidence and grade recovery and response completeness before investing further in exit logic. No additional output parsing can distinguish these matched passing transcripts alone.

Evidence in `~/.local/state/lca/experiments/finish-red-1227/` includes manifest.json, theory.json, replay.py, tree, results and per-case workspaces, grades and transcripts. Grader controls are in the preceding screen's grades2.log.
