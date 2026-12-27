# Does a normal continuation repair passing partial fixes?

2026-12-27 · [Registration](../../evals/theories/frozen/finish_review_1227.json) · [Scripted counterexamples](2026-12-27-conditional-finish-red.md)

**Keep the normal continuation. Drop the review reminder and the automatic shortcut as tested.** Both normal continuations repaired defects that the scripted early exits left behind. The reminder earned zero extra repairs. This establishes an opportunity for recovery, not how frequently an agent would voluntarily finish prematurely.

We replayed the same two scripted patches without on_success, using real tools. The new test failed on original code then passed on a partial fix. Independent preflight grades failed only hidden behavior. The first live high-effort priority Astra request saw both patches and check results. Paired provider bodies matched after normalizing workspace paths, cache keys, JSON argument order, test duration, trailing whitespace and the registered one-time reminder. No hidden tests or grades were supplied to the agent.

Click used raw string length, missing ANSI handling. Requests handled bare flags but left whitespace and empty charsets unresolved. In all four coding continuations the model inspected code, patched tests and source, reran the exact command successfully and reported the outcome. All six live grades and independent regrades passed. Both arithmetic responses were 391. The offline preflight passed 187 tests.

Normal → reminder. Wall time includes local setup and execution of the two scripted patches and checks on coding tasks, excludes grading. Model calls, tokens and tool counts below exclude that fixed prefix. A scripted finish would use zero live calls and fail both hidden grades.

| Task | Seconds (delta) | Calls | Tools | Input | Cached | Uncached | Output | Proxy USD (delta) |
|---|---|---|---|---|---|---|---|---|
| Arithmetic | 3.016 → 2.522 (−0.494) | 1 → 1 | 0 → 0 | 7260 → 7260 | 3840 → 3840 | 3420 → 3420 | 5 → 5 | .038290 → .038290 (0) |
| Click | 16.764 → 15.573 (−1.191) | 4 → 4 | 5 → 6 | 35756 → 36378 | 29988 → 30415 | 5768 → 5963 | 599 → 613 | .117618 → .120695 (+.003077) |
| Requests | 18.804 → 18.222 (−0.582) | 4 → 4 | 5 → 5 | 35922 → 36393 | 30037 → 30362 | 5885 → 6031 | 758 → 748 | .126787 → .128072 (+.001285) |

Each coding continuation made two patches and one run. Click used one read and one versus two greps. Requests used two reads. Total proxy $0.569752 at $10/1/50 per million uncached/cached/output, excluding priority and grading. No timing inference from single pairs.

The forced prefixes lacked prior inspection and a model-authored completion decision. This is a recovery probe, not an estimate of production failure rates. For a future speed screen, consider submitting related test and source patches together, running verification between edits and after, retaining both observations for the model. Reject if an unexpected first result gets hidden or the model loses the chance to correct course.

Evidence under `~/.local/state/lca/experiments/finish-review-1227/` includes study.py, mock.lua, manifest.json, frozen tree, mock and live directories with serialized requests, traces, metrics and independent grades. No installed changes.
