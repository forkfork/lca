# Sequential verification of a regression and source patch

The [continuation probe](2026-12-27-conditional-finish-review.md) found real repairs after passing checks. Both screens here keep the final review. The opportunity is to save the request between writing a regression and implementing its fix. Both use priority Astra high, independent grades and regrades, $10/1/50 per million uncached/cached/output tokens excluding priority and grading. Preflight passed 187 Python tests and known good/bad grader controls. Each prototype passed 12 scripted cases across Click and Requests, including surprise pass, wrong failure name, invalid patch and unsupported or inconsistent command.

## Two calls in one response — drop

[Registration](../../evals/theories/frozen/pair_1227.json). The first live coding treatment failed activation and the screen stopped. In pair-1227/cell-3 call 1:2, the model set expect_failure but sent the test patch alone. The harness incorrectly deferred it with a message suggesting a result existed. The next call edited the source. The model then reversed the edit, added the test, ran it and restored the fix. Both Click artifacts passed, including independent regrade. This is a protocol failure. No Requests pair launched.

Baseline → treatment. Time in seconds. Token columns show input / cached / uncached / output.

| Task | Time (delta) | Model | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 2.720 → 3.144 (+0.424) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7350/3840/3510/5 | .038200 → .039190 (+.000990) |
| Click | 16.111 → 30.248 (+14.137) | 4 → 7 | 6 → 9 | 35126/29208/5918/590 → 62875/56454/6421/1111 | .117888 → .176214 (+.058326) |

Each coding run used a grep and a read. Patches executed went from two to four, runs from two to three. The deferred call did not execute. Total proxy $0.371492 including the halted cell. Evidence under `~/.local/state/lca/experiments/pair-1227/`.

## Nested source update — drop

[Fresh registration](../../evals/theories/frozen/nested_1227.json). LCA_PAIR=1 now exposes then_fix on a single test patch. Its nested method name, source path and diff let LCA check the regression before issuing a source update. Only verbose Python unittest checks were supported. The guard matches the failing method and failure counts, so it cannot prove the cause of the failure. An offline serialization issue required accepting a JSON-encoded object before freezing this screen. The 12 scripted cases passed after the repair.

Both coding treatments activated. Each returned exit 1 followed by exit 0 within one batch. The next provider request included both observations. All six live cells passed independent grading, regrading and protocol checks, and final reports reflected the checks.

| Task | Time (delta) | Model | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 3.035 → 2.754 (−0.281) | 1 → 1 | 0 → 0 | 7250/3840/3410/5 → 7350/3840/3510/5 | .038190 → .039190 (+.001000) |
| Requests | 19.467 → 20.877 (+1.410) | 4 → 4 | 7 → 7 | 37846/30121/7725/860 → 36719/28211/8508/868 | .150371 → .156691 (+.006320) |
| Click | 16.679 → 17.200 (+0.521) | 4 → 4 | 7 → 8 | 34770/28981/5789/662 → 34410/28457/5953/646 | .119971 → .120287 (+.000316) |

Both arms executed two patches and two runs per coding task. Requests used two reads and a grep each. Click used two greps each and one versus two reads. Controls had no tools. Total proxy $0.624700. Coding elapsed rose 36.146 → 38.077 s (+5.34%) against the 8% savings gate. Coding proxy rose $0.270342 → $0.276978 (+2.45%). Neither task saved a request.

In cell-3 the baseline combined a source read with writing the regression. In cell-2 the nested version needed that read in a separate request before writing both patches. In cell-4 the baseline inspected in one round, while cell-5 split inspection across two. These single pairs show how a saved edit request can disappear. They do not establish a general slowdown. Future work should measure whether the first inspection contains the specific source needed for an edit, before adding another execution path.

Evidence under `~/.local/state/lca/experiments/nested-1227/` and the first study directory includes manifests, study.py, frozen trees, mock cases, requests, trajectories, transcripts, grades and regrades. No installed changes.
