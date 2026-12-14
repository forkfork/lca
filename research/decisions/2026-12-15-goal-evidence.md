# Local goal completion with independent artifact evidence

The [offline pilot](../../evals/goals/README.md) now lets a trusted caller
supply a read-only predicate. After the required command passes and the
agent claims completion, a positive verdict completes the goal. A negative
verdict invalidates the pass and permits at most one corrective turn within
budget. The agent receives a generic mismatch notice and must obtain fresh
evidence. An exception, unknown verdict or repeated mismatch pauses.
The caller supplies the contract. No shell authorization or automatic
natural-language acceptance criteria are added.

## Offline contract

A scripted provider used real patches and attached shell checks. The
command checked only the first file. On the same first-turn evidence the
command-only pilot accepted the partial result. The candidate requested
one corrective turn and an external Python grader verified both files.
Total work was two turns, four tool calls and four scripted responses.
Control cases retained their original counts. No model spend. This
demonstrates recovery from a constructed mistake, not its frequency.

## Live setup

The visible check covers just the first line of one file. Route edits
must update active regions while preserving disabled entries. Release
edits must update both stable records and leave preview unchanged. Lua
checks known expected contents, Python independently checks the complete
file set, exact bytes and last verification. They share the specification.
The recovery message contains no expected bytes. Preflight rejected a
partial edit even when the command passed, stale checks and extra files.

Astra 6.3, high effort and priority, d9d7044 with current local checkpoint
and output changes, synchronous pilot only. Seed 7281, alternating coding
arm order. A model response is one provider call. The proxy uses 10/1/50
per million uncached input, cached input and output tokens. Differences
are trial minus base. Raw evidence lives under ~/.local/state/lca/experiments.

## First screen stopped

[goalaccept-1215 registration](../../evals/theories/frozen/astra63_goalaccept_1215.json).
Cell 2 passed the required command after both edits. A supplemental
Python command then compared both files byte for byte and exited zero.
The final files were correct. An arbitrary later shell command can mutate
state, so the pilot invalidated the check and paused before the predicate.
This is a false pause under the requested objective and a failed protocol
grade. Three cells remained unlaunched. No paired coding conclusion.

| Task | Arm | Turns | Reviews | Responses | Tools | Input | Cached | Output | Gross | Seconds | Proxy | Operations |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| simple_prompt | base | 1 | 0 | 1 | 0 | 7688 | 3840 | 5 | 7693 | 1.842 | 0.04257 |  |
| simple_prompt | trial | 1 | 0 | 1 | 0 | 7686 | 3840 | 5 | 7691 | 1.726 | 0.04255 |  |
| Difference | | 0 | 0 | 0 | 0 | -2 | 0 | 0 | -2 | -0.116 | -2e-05 | |
| route_sync | trial | 1 | 0 | 4 | 6 | 33369 | 28299 | 575 | 33944 | 15.24 | 0.107749 | run 3, read 1, apply_patch 2 |

## Fresh screen with required verification last

[goalorder-1215 registration](../../evals/theories/frozen/astra63_goalorder_1215.json).
Both arms now get the same ordering instruction. Only the trial runs the
artifact predicate. All six live grades and request checks passed.
Offline regrading matched the live log exactly and frozen hashes verified.
All four coding runs inspected files, applied two patches, performed
supplemental checks and ran the required command last. Both trial reviews
returned true on the first attempt.

| Coding totals | Base | Trial |
|---|---:|---:|
| Correct objectives | 2/2 | 2/2 |
| Turns | 2 | 2 |
| Responses | 10 | 10 |
| Tools | 12 | 12 |
| Gross tokens | 84,924 | 84,967 |
| Seconds | 30.585 | 30.519 |
| Proxy | 0.227511 | 0.224781 |

**Decision — hold in the evaluation pilot.** No natural partial completion
occurred, so the registered reliability target remains unproven. Two
pairs cannot establish overhead equivalence. The ordering change is shared
and was not independently randomized. The predicate in this study assumes
a known file contract. It cannot judge arbitrary conversational objectives.
A useful next test is recovery from a checkpoint where the verification
is green and a documented secondary requirement is still missing.

| Task | Arm | Turns | Reviews | Responses | Tools | Input | Cached | Output | Gross | Seconds | Proxy | Operations |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| simple_prompt | base | 1 | 0 | 1 | 0 | 7687 | 3840 | 5 | 7692 | 1.756 | 0.04256 |  |
| simple_prompt | trial | 1 | 0 | 1 | 0 | 7688 | 3840 | 5 | 7693 | 1.816 | 0.04257 |  |
| Difference | | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0.06 | 1e-05 | |
| route_sync | trial | 1 | 1 | 5 | 6 | 42064 | 37006 | 509 | 42573 | 16.463 | 0.113036 | run 3, read 1, apply_patch 2 |
| route_sync | base | 1 | 0 | 5 | 6 | 41930 | 36880 | 529 | 42459 | 15.34 | 0.11383 | run 3, read 1, apply_patch 2 |
| Difference | | 0 | 1 | 0 | 0 | 134 | 126 | -20 | 114 | 1.123 | -0.000794 | |
| release_sync | base | 1 | 0 | 5 | 6 | 41941 | 36881 | 524 | 42465 | 15.245 | 0.113681 | run 3, read 1, apply_patch 2 |
| release_sync | trial | 1 | 1 | 5 | 6 | 41902 | 36875 | 492 | 42394 | 14.056 | 0.111745 | run 3, read 1, apply_patch 2 |
| Difference | | 0 | 1 | 0 | 0 | -39 | -6 | -32 | -71 | -1.189 | -0.001936 | |
