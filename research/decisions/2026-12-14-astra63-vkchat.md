# Conversational retrieval of a build note

The [previous selector](2026-12-14-astra63-vkselect.md) returned linker history
for an explanation and missed an unnamed bug. We froze [56 synthetic examples](../archive/vkchat-20261214/cases)
before scoring. Each line has a 1/0 label, current user request and optional
prior assistant message. The target was usefulness for implementing or verifying
Valkey SDS changes under the same standalone build. The same author made the
labels and rules. Treat the scores as development results. No suitable user
Valkey conversations were identified in the local session sample.

| Method | TP | FP | FN | Precision | Recall | F0.5 |
|---|---:|---:|---:|---:|---:|---:|
| Existing name or path |5|11|19|31.2%|20.8%|.284|
| Weighted keywords |15|10|9|60.0%|62.5%|.605|
| BM25 |21|27|3|43.8%|87.5%|.486|
| Multilingual E5 small |23|25|1|47.9%|95.8%|.532|
| Contextual Lua rule |23|2|1|92.0%|95.8%|.927|
| Astra batch 1 |24|1|0|96.0%|100%|.968|
| Astra batch 2 |24|0|0|100%|100%|1.000|

The [offline rule](../archive/vkchat-20261214/intent.lua) checks topic and
action words and consults the preceding message for short follow-ups.
Run `lua5.5 research/archive/vkchat-20261214/test.lua` to reproduce its counts.
It missed “ship the fix” and fired on a README edit and a request for a fix
without editing. BM25 and E5 chose the nearest of four positive and four
negative descriptions with no threshold tuning. Only this setup was tested.
The offline rule won among the initial non-model-call methods. The live driver
only supplied a single user message. Follow-ups were evaluated offline.

[Separate Astra calibration](../../evals/theories/frozen/astra63_vkask_1214.json)
used two fresh requests containing the same shuffled unlabeled list. The
only mistake was a request to summarize a prior regression test. Each batch
took one response and zero tools. Input/cached/output were 8653/3840/191
and 8651/3840/197, elapsed 5.88 and 5.40 seconds, proxy 0.06152 and 0.06180.
Both cleared the calibration threshold for testing individual requests.
These results do not establish the cost or quality of per-turn routing.

## [Live comparison](../../evals/theories/frozen/astra63_vkchat_1214.json)

**Advance to independent validation only.** All six runs passed original and
independent grading. The control used the previous exact selector. The trial
used the frozen rule in its place with unchanged dependency checks and index.
The old selector triggered on the named read-only question and missed the
anonymous fix. The new rule reversed both decisions. Request audits showed
−29 and +29 initial tokens respectively, no decoys and no arithmetic notes.
Both explanations reported 58 00 61 and identified the NUL stopping condition.
Both fixes passed hidden tests, allowed scope, standalone verification, diff
checks and detected the pre-edit defect.

Trial4 hit the predicted linker error. Trial5 avoided it but used Git HEAD
for its initial negative test. HEAD already had a working implementation.
It reconstructed the pre-edit behavior and retried successfully. Independent
grading used the actual defective fixture. Source-trigger replay would have
delivered on response one for all four runs, including both explanations.

Non-arithmetic totals were 9 → 9 responses, 17 → 15 tools, 110396 → 110174
input, 19516 → 19550 uncached, 2187 → 1905 output, 51.056 → 46.868 seconds,
0.395390 → 0.381374 proxy. One pair per task is insufficient to infer savings.
Next collect independently labeled conversational requests across repositories
and test whether Astra can signal verification intent during its existing first
response. Avoid deploying a growing list of domain words on this evidence.

Rows subtract exact from contextual. Proxy weights per million are 10/1/50
for uncached, cached and output tokens. Frozen inputs, scores, raw runs and
regrades are under ~/.local/state/lca/experiments/astra63-vkchat-1214 and
astra63-vkask-1214.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 13 | 3.158 | 0.04314 |  |
| 1 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7707 | 3840 | 3867 | 5 | 1.943 | 0.04276 |  |
| | Change | | | 0 | 0 | 0 | 0 | 2 | 0 | 2 | -8 | -1.215 | -0.00038 |  |
| 2 | valkey_sds_map | trial | True | 3 | 2 | 0 | 0 | 28574 | 22528 | 6046 | 119 | 7.681 | 0.088938 | grep 1, read 1 |
| 3 | valkey_sds_map | base | True | 3 | 3 | 0 | 0 | 28987 | 22656 | 6331 | 163 | 8.434 | 0.094116 | grep 2, read 1 |
| | Change | | | 0 | -1 | 0 | 0 | -413 | -128 | -285 | -44 | -0.753 | -0.005178 | grep -1, read 0 |
| 4 | valkey_sds_slice | base | True | 6 | 14 | 3 | 0 | 81409 | 68224 | 13185 | 2024 | 42.622 | 0.301274 | apply_patch 3, find 1, grep 3, read 2, run 5 |
| 5 | valkey_sds_slice | trial | True | 6 | 13 | 0 | 0 | 81600 | 68096 | 13504 | 1786 | 39.187 | 0.292436 | apply_patch 2, find 1, grep 3, read 3, run 4 |
| | Change | | | 0 | -1 | -3 | 0 | 191 | -128 | 319 | -238 | -3.435 | -0.008838 | apply_patch -1, find 0, grep 0, read 1, run -1 |
