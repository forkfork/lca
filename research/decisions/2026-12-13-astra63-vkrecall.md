# Transfer of a frozen build observation across Valkey tasks

**Advance to broader validation.** The [registered screen](../../evals/theories/frozen/astra63_vkrecall_1213.json)
met its reliability gate. No production change.

The [earlier study](2026-12-13-astra63-vklink.md) extracted a repeated
sdswrite → _serverAssert link failure from sdstrim sessions. Its control
trial5 reproduced the error in response four. We reused that study's frozen
trial driver byte for byte. The only difference from stock was the observation
attached when the standalone compile command matched. It named neither new
function and contained no workaround. No new results entered the memory.

We injected two defects into separate copies of Valkey
8522802fe32a9b92231c3a1dbf1592aa5722c753. Every session began fresh on LCA
d9d7044 with Astra 6.3 high priority. Pairs used opposite arm order.
Each grader accepted the unmodified implementation with a detecting test,
rejected the injected bug, and rejected a test returning success unconditionally.
Offline the trigger stayed silent on src/util.c and a modified link command.
We audited actual provider requests for delivery and absence in controls.
All six grades and regrades passed. Every coding artifact passed hidden checks
and included a regression that failed on the injected bug and passed on the
fix. All agents ran final standalone checks and git diff --check.

* **sdssubstr** returned early for an out-of-range start and retained stale
  data. Stock trial3 linked sdswrite, encountered the predicted error in
  response four and rewrote the test. Trial2 with memory used SDS_TYPE_5
  directly. Its first test failed on the defect as intended. Responses fell
  6 → 5 and estimated cost fell 0.314066 → 0.208446.
* **sdsmapchars** stopped at an embedded zero. Both trial4 and trial5 used
  SDS_TYPE_5 immediately and took five responses. With memory, output rose
  by 111 tokens and elapsed time rose by 2.99 seconds.

Affected coding runs fell from 1/2 to 0/2 with no replacement linker failures.
Stock → memory totals were 11 → 10 responses, 23 → 22 tools, 136,811 → 114,874
input (−16.0%), 27,115 → 18,746 uncached, 2,732 → 2,368 generated (−13.3%),
57.76 → 55.06 seconds (−4.7%) and 0.517446 → 0.401988 proxy (−22.3%).
One avoided failure and cache variation dominate this single pair per task.
These figures exclude historical learning costs. Both defects share a file
and build. No live accumulation, changed dependency with identical command,
or unrelated repository was tested. Next test a sequence with a changed
dependency under the same command and compare cumulative costs.

Rows show trial minus base. Proxy rates are 10/1/50 per million uncached,
cached and generated tokens. Arithmetic controls are excluded from coding
totals. Local evidence including build.py, control.py, hashes, manifests,
frozen trees, requests, trajectories and independent grades is in
`~/.local/state/lca/experiments/astra63-vkrecall-1213/`.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.036 | 0.04275 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 1.82 | 0.04273 |  |
| | Change | | | 0 | 0 | 0 | 0 | 2 | 0 | 2 | 0 | 0.216 | 2e-05 |  |
| 2 | valkey_sds_slice | trial | True | 5 | 11 | 2 | 0 | 59527 | 49536 | 9991 | 1180 | 27.877 | 0.208446 | apply_patch 2, find 1, grep 2, read 2, run 4 |
| 3 | valkey_sds_slice | base | True | 6 | 12 | 1 | 0 | 76930 | 59776 | 17154 | 1655 | 33.561 | 0.314066 | apply_patch 3, find 1, grep 3, read 1, run 4 |
| | Change | | | -1 | -1 | 1 | 0 | -17403 | -10240 | -7163 | -475 | -5.684 | -0.10562 | apply_patch -1, find 0, grep -1, read 1, run 0 |
| 4 | valkey_sds_map | base | True | 5 | 11 | 2 | 0 | 59881 | 49920 | 9961 | 1077 | 24.195 | 0.20338 | apply_patch 2, find 1, grep 2, read 2, run 4 |
| 5 | valkey_sds_map | trial | True | 5 | 11 | 2 | 0 | 55347 | 46592 | 8755 | 1188 | 27.185 | 0.193542 | apply_patch 2, find 1, grep 2, read 2, run 4 |
| | Change | | | 0 | 0 | 0 | 0 | -4534 | -3328 | -1206 | 111 | 2.99 | -0.009838 | apply_patch 0, find 0, grep 0, read 0, run 0 |
