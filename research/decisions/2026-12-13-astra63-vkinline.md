# Delivering build history with source results

**Drop deferred delivery for this case.** The [registered comparison](../../evals/theories/frozen/astra63_vkinline_1213.json)
missed its response and elapsed limits. Keep the simpler upfront observation
as the experimental baseline. No production change.

In [the transfer study](2026-12-13-astra63-vkrecall.md) trial2 and trial5
searched src/sds.c in their first response. Both drivers here used the same
build filter and historical fact. Base added it to developer context. Trial
held a session-local path table and appended the observation once to the first
successful matching read or grep result. There was no new model tool. This
adds state and relies on grep display formatting. It only tests delivery.

Six fresh Astra 6.3 high priority launches passed grading and independent
regrading. All coding runs compiled and ran their regression and checked diffs.
Every test failed on the injected defect and passed on the fix. Hidden checks
passed. Neither arm hit the linker problem. The simple controls received no
note. Actual requests showed the deferred observation once in the first grep
output, visible from response two onward, before any edit in both tasks.

* sdsmapchars saved 28 initial tokens (9,266 → 9,238), tied at five responses,
  but added 3,961 total input tokens. The first implementation search matched
  26 lines versus four in base.
* sdssubstr saved 29 initial tokens (9,273 → 9,244) but added 11,014 total
  input tokens. Trial5 used separate turns for original and fixed builds,
  taking six responses versus five. One pair cannot attribute this to timing.

Coding totals, upfront → deferred, were 10 → 11 responses, 21 → 23 tools,
119,614 → 134,589 input (+12.5%), 20,030 → 23,101 uncached, 2,321 → 2,448
output (+5.5%), 52.33 → 60.64 seconds (+15.9%) and 0.415934 → 0.464898
estimated cost (+11.8%). Both tasks needed the same file early. This does
not measure savings on a mix of unrelated work.

Offline lookup tests covered missed searches, errors, duplicates and unrelated
paths. Exploratory replay with 1,000 synthetic unrelated path keys delivered
once before editing on eight SDS traces and stayed silent on four util traces
(vkfirstgrep coding runs and vkrecall trial2–5). No model calls in replay.

Changes subtract upfront from deferred. Proxy rates are 10/1/50 per million
uncached input, cached input and output tokens. Local frozen trees, scripts,
hashes, manifests, requests, trajectories and regrades are under
`~/.local/state/lca/experiments/astra63-vkinline-1213/`.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 1.955 | 0.04274 |  |
| 1 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 3.091 | 0.04273 |  |
| | Change | | | 0 | 0 | 0 | 0 | -1 | 0 | -1 | 0 | 1.136 | -1e-05 |  |
| 2 | valkey_sds_map | trial | True | 5 | 11 | 2 | 0 | 62175 | 50816 | 11359 | 1069 | 26.881 | 0.217856 | apply_patch 2, find 1, grep 4, run 4 |
| 3 | valkey_sds_map | base | True | 5 | 10 | 0 | 0 | 58214 | 48640 | 9574 | 1136 | 25.89 | 0.20118 | apply_patch 2, find 1, grep 2, read 2, run 3 |
| | Change | | | 0 | 1 | 2 | 0 | 3961 | 2176 | 1785 | -67 | 0.991 | 0.016676 | apply_patch 0, find 0, grep 2, read -2, run 1 |
| 4 | valkey_sds_slice | base | True | 5 | 11 | 1 | 0 | 61400 | 50944 | 10456 | 1185 | 26.443 | 0.214754 | apply_patch 2, find 1, grep 2, read 2, run 4 |
| 5 | valkey_sds_slice | trial | True | 6 | 12 | 1 | 0 | 72414 | 60672 | 11742 | 1379 | 33.763 | 0.247042 | apply_patch 2, find 1, grep 2, read 2, run 5 |
| | Change | | | 1 | 1 | 0 | 0 | 11014 | 9728 | 1286 | 194 | 7.32 | 0.032288 | apply_patch 0, find 0, grep 0, read 0, run 1 |
