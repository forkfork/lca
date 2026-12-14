# Evidence for conversational file goals

[Offline contract and sensitivity check](../../evals/goals/README.md).
Keep the change in the evaluation pilot. There is no live adoption result.

| Completion decisions | Old | Path evidence | With single-file rerun |
|---|---:|---:|---:|
| Unsupported examples accepted | 10/10 | 0/10 | 0/10 |
| Conversational checks accepted | 2/2 | 2/2 | 2/2 |
| Exact command checks accepted | 4/4 | 4/4 | 4/4 |
| Reproduced regressions accepted as conversational | 4/4 | 0/4 | 4/4 |
| Green-only suites accepted as conversational | 4/4 | 0/4 | 0/4 |

The last two rows reinterpret existing traces with their exact command
requirement removed. The four green-only runs now need one review.
Completion is still available after a reread. The prior pilot credited
even pwd and true after a patch. With a scripted provider and real local
tools, a patch with attached pwd now triggers a single review, followed
by a native read and completion. That case used two turns, three tools
and four scripted responses. An external grader checked the file.

These results measure decisions on recorded events. There were no fresh
provider calls, token costs or live latency measurements. The replay scripts,
previous boundary and path-only comparison are under
~/.local/state/lca/experiments/goalpaths-1215.

Path matching is a heuristic. A command that prints a filename with
unrelated details can still pass. Equivalent path spellings or silent
checks can trigger extra review. A rerun may pass for unrelated reasons.
The pilot tracks native patch paths and the latest failed shell command,
not all side effects. A trusted artifact predicate remains preferable
when a concrete contract exists.
