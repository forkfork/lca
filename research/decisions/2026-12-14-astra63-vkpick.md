# Choosing project memories during first inspection

**Archive this version.** The [registered screen](../../evals/theories/frozen/astra63_vkpick_1214.json)
passed the selection tests and missed the per-task response and pooled elapsed
limits. Production is unchanged.

In [vkchat](2026-12-14-astra63-vkchat.md), trial2 and trial5 both looked
at src/sds.c in response one. Only the latter needed a standalone test.
Here base used the same Lua intent rule. Trial preserved the build and
dependency checks and replaced the intent rule with [optional recall](../archive/vkpick-20261214/).
Three titles in the tool description exposed one historical linker observation
and two alternatives taken from project guidance. Each session had its own
driver process. These are hand-written titles, so the study does not test
automatic catalog generation or selection among many similar entries.

All six original grades and independent regrades passed. Both arithmetic
controls omitted the tool. Initial coding prompts grew by 31 and 61 tokens.
On the anonymous fix trial2 requested m2 once in batch one alongside two
successful greps and a shell check. The second request carried the observation.
Both arms used five responses, passed hidden tests, verified the regression
against the defective input and fix, and checked diffs. Neither hit a linker
failure. The control command that failed was the intended regression.

On the read-only question neither retrieved history. Both correctly reported
58 00 61 and explained the embedded zero. Trial4's grep included implementation
expressions and exposed the loop. Trial5 searched only the function name in
src/sds.c and needed a 13-line read to see the loop. That explains the extra
response. A single pair cannot show that the tool caused the search difference.

Excluding arithmetic, Lua → model totals were 7 → 8 responses, 14 → 13 tools,
79,975 → 89,044 input, 16,871 → 15,188 uncached, 1,428 → 1,455 output,
38.03 → 47.80 seconds (+25.7%) and 0.303214 → 0.298486 proxy (−1.6%).
The repair alone took 6.91 seconds longer despite equal responses. Both
approaches routed correctly. To distinguish them, test requests the Lua rule
misclassified on fresh examples and repeat pairs to measure turn variance.

Rows subtract Lua from model. Proxy rates are 10/1/50 per million uncached,
cached and generated tokens. Frozen trees, scripts, hashes, requests,
trajectories and regrades are in ~/.local/state/lca/experiments/astra63-vkpick-1214/.
| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 2.875 | 0.04273 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.463 | 0.04275 |  |
| | Change | | | 0 | 0 | 0 | 0 | -2 | 0 | -2 | 0 | 0.412 | -2e-05 |  |
| 2 | valkey_sds_slice | trial | True | 5 | 10 | 0 | 0 | 59997 | 51584 | 8413 | 1291 | 37.931 | 0.200264 | apply_patch 2, grep 2, read 2, recall 1, run 3 |
| 3 | valkey_sds_slice | base | True | 5 | 12 | 2 | 0 | 60643 | 50048 | 10595 | 1258 | 31.02 | 0.218898 | apply_patch 2, find 1, grep 3, read 2, run 4 |
| | Change | | | 0 | -2 | -2 | 0 | -646 | 1536 | -2182 | 33 | 6.911 | -0.018634 | apply_patch 0, find -1, grep -1, read 0, recall 1, run -1 |
| 4 | valkey_sds_map | base | True | 2 | 2 | 0 | 0 | 19332 | 13056 | 6276 | 170 | 7.014 | 0.084316 | grep 2 |
| 5 | valkey_sds_map | trial | True | 3 | 3 | 0 | 0 | 29047 | 22272 | 6775 | 164 | 9.864 | 0.098222 | grep 2, read 1 |
| | Change | | | 1 | 1 | 0 | 0 | 9715 | 9216 | 499 | -6 | 2.85 | 0.013906 | grep 0, read 1 |
