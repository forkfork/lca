# Conditional completion screen, 2026-12-27

**Advance to adversarial validation only.** Keep the installed agent unchanged. [Registration](../../evals/theories/frozen/finish_1227.json). In effort-replica-1226/cell-6, call 1:4 spent 3.72 s reporting after 1:3 verified the fix.

The prototype adds an optional on_success reply on a standalone apply_patch. It requires the requested verbose Python unittest command, successful batch and exit, and a recognized clean output with matching positive test count. Otherwise the model continues. This adds a schema field, a test-output parser and an early return in core. It does not independently establish task completion.

All six live runs passed grading, regrading and serialized request audits on priority Astra high. Both coding pairs showed attached exit 1 then exit 0 in both arms, with regression detection on original code, hidden checks and scope independently graded. Conditional completion activated twice. Baseline → treatment, one pair each.

| Task | Seconds (delta) | Model | Tools | Input | Cached | Uncached | Output | Proxy USD (delta) |
|---|---|---|---|---|---|---|---|---|
| Arithmetic | 2.538 → 3.161 (+0.623) | 1 → 1 | 0 → 0 | 7251 → 7313 | 3840 → 3840 | 3411 → 3473 | 5 → 5 | .038200 → .038820 (+.000620) |
| Requests | 21.489 → 17.154 (−4.335) | 4 → 3 | 7 → 6 | 34012 → 25487 | 24435 → 19598 | 9577 → 5889 | 1002 → 810 | .170305 → .118988 (−.051317) |
| Click | 15.200 → 14.329 (−0.871) | 4 → 3 | 6 → 6 | 34039 → 25600 | 28499 → 19955 | 5540 → 5645 | 599 → 603 | .113849 → .106555 (−.007294) |

Each coding run used one grep, one read, two patches and two runs, plus one extra read for Requests baseline. Coding elapsed fell 36.689 → 31.483 s (14.19%, gate 8%). Coding proxy fell $0.284154 → $0.225543 (20.63%). Both task caps and pooled cost cap passed. Total $0.586717 at $10/1/50 per million uncached/cached/output, excluding priority and grading. Both coding controls randomly ran first. The extra read and cache differences confound attribution. Click alone saved 5.73%. Both replies duplicated verification details.

## Counterexample and next gate

In check2-finish-click_options a scripted provider edited unrelated files, then ran the correct command against unchanged tests. The runtime returned “Ready” after one passing test. Independent grading failed scope, hidden behavior and detection of the original bug (mock-grade.json). This deliberately invalid mock is separate from the six live runs. A clean test report can hide missing work. Guard tests rejected warnings, skipped tests, empty output, mismatched counts and a different command. The mock also continued after exit 1.

Before broader timing tests, require fallback on this counterexample and exercise partial fixes, explicit explanation requirements, cancellation and misleading passing suites. Check whether requiring a matching failed regression before success helps without losing common cases. Avoid expanding to more output parsers until this is resolved.

Frozen source, manifest, study.py, guard.lua, mock fixtures, grader checks, preflight2.log (187 passed), cell-0 through cell-5 and report.py are under `~/.local/state/lca/experiments/finish-1227/`.
