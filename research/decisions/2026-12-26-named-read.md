# Focused Python reads need a controlled comparison

[Screen registration](../../evals/theories/frozen/named_read_1226.json).
All six cells passed independent regrading. One of two candidate coding
calls used the mechanism, missing the activation gate. No adoption.
The default agent and installed read semantics are unchanged.

| Task | Focus | Responses | Tools | Input | Cached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Simple | off | 1 | 0 | 7251 | 3840 | 5 | 2.704 | .038200 |
| Simple | on | 1 | 0 | 7252 | 3840 | 5 | 2.895 | .038210 |
| Metrics | off | 6 | 8 | 61794 | 53094 | 1088 | 32.815 | .194494 |
| Metrics | on | 4 | 6 | 36674 | 29966 | 1008 | 20.929 | .147446 |
| Path | off | 4 | 6 | 38450 | 31232 | 886 | 20.664 | .147712 |
| Path | on | 4 | 6 | 34165 | 28447 | 749 | 17.430 | .123077 |

Coding input fell from 100,244 to 70,839 tokens, a 29.3% difference.
Most came from the pair where the treatment never activated. In cell 3
call 1:1 the agent searched for imports and metrics in one grep. Cell 2
instead read the first page then searched then read the target range.
No treatment result had been seen before that choice.

Both path runs requested run.py without offsets alongside test_paths.py.
The second serialized provider request in cell 4 contained the focused
lines 61–106, 2,420 bytes instead of 7,357. This pair used 11.1% less
input, 16.7% lower estimated cost and 15.7% less time with identical
call counts. The task repeats the previous grep screen. One pair is
insufficient evidence. All coding artifacts passed hidden behavior,
scope and independent regression checks on original and edited source.

The prototype lives only in ~/.local/state/lca/experiments/named-read-1226/
with manifest, graders, exact provider requests, transcripts and regrades.
The prompt named a unique function. Explicit offsets and limits, small
files and ambiguous references retain ordinary reads. $0.689139 total
proxy (10/1/50 per million uncached/cached/output), excluding priority
pricing and grader time. Next isolate tool behavior on fixed first calls.

## Fixed opening reads

The [offline follow-up](../../evals/theories/fixed_read_offline_1226.md)
held the first read arguments constant and checked exact numbered source
lines against the frozen files and the observed edits. The seven actual
reads returned 23,089 bytes with normal reads and 7,270 bytes with focus
(−15,819 bytes, −68.5%). Four reads of test files were identical.
This is a paired replay of two tasks with repeated paths. No model ran.

| Source | Cell | Normal B | Focus B | Full target and edit sites, normal → focus |
|---|---:|---:|---:|---|
| run.py, grader_metrics | 2 | 7357 | 1412 | no → yes |
| run.py, scenario_environment | 4 | 7357 | 2420 | yes → yes |
| run.py, scenario_environment | 5 | 7357 | 2420 | yes → yes |

Cell 3 used grep. A separate synthetic default read there returned 1412
instead of 7357 bytes and covered its edits too. It is excluded above.
Negative coverage checks passed. The experiment directory contains
replay.py, replay.lua, replay.sha, replay.log and the paired raw texts.

Advance only to matched validation on unfamiliar files. Check cases
where imports, neighboring helpers and call sites matter. Correct target
coverage alone cannot show the model needed no other context.
