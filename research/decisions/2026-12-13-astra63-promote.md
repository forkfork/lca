# Reusing a passing experimental patch

**Advance to broader validation for output savings only.** The [registered
screen](../../evals/theories/frozen/astra63_promote_1213.json) cleared its 10%
output threshold by half a percentage point. No default change.

In the [previous study](2026-12-13-astra63-lab.md), trial3 and trial5 repeated the
winning diff in apply_patch with an attached check. We compared that experiment
driver with [reference reuse](../archive/patch-trials-20261213/promote.patch)
on the same two source tasks and an arithmetic control. Both used frozen 2431928
drivers, GPT-6.3 Astra high priority and the same prompts and grading. Each pair
ran once in randomized order. All six runs passed independent regrading and
request checks. Offline tests rejected stale source, workload and probe inputs,
a losing candidate and repeated use. This trusted single-session prototype
assumes the latest comparison is intended and trusts the probe output.

On coding tasks output fell 999 → 894 (−10.5%), with savings of 24 and 81.
Input rose 94,815 → 97,704 (+3.0%). Elapsed fell 32.608 → 30.765 seconds
(−5.7%) and proxy cost fell 0.295380 → 0.269484 (−8.8%). Cache use varied.
Both used 10 responses and 12 tools with no patch failures. In trial2 and
trial5 the model selected B and A respectively, and verified the checkout.

Every coding trajectory read the beginning of subject.py and the probe, searched
for the target in a second response, compared the variants, applied and verified
in one response, then reported. Reusing the patch shortened the edit message
without removing a step. Both tasks supplied alternatives. Test fresh tasks
with longer diffs and repeated pairs against both stock and the earlier tool
before deciding whether the state and extra schema are worthwhile.

Rows show trial minus base. Proxy rates are 10/1/50 per million uncached input,
cached input and output tokens. Frozen trees, hashes, scripts, requests, responses,
trajectories and grades are in ~/.local/state/lca/experiments/astra63-promote-1213/.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7809 | 3840 | 3969 | 5 | 2.392 | 0.04378 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7789 | 3840 | 3949 | 5 | 1.766 | 0.04358 |  |
| | Change | | | 0 | 0 | 0 | 0 | 20 | 0 | 20 | 0 | 0.626 | 0.0002 |  |
| 2 | probe_dasherize | trial | True | 5 | 6 | 1 | 0 | 47204 | 40448 | 6756 | 439 | 15.086 | 0.129958 | apply_patch 1, experiment 1, grep 1, read 2, run 1 |
| 3 | probe_dasherize | base | True | 5 | 6 | 1 | 0 | 47014 | 38912 | 8102 | 463 | 15.612 | 0.143082 | apply_patch 1, experiment 1, grep 1, read 2, run 1 |
| | Change | | | 0 | 0 | 0 | 0 | 190 | 1536 | -1346 | -24 | -0.526 | -0.013124 | apply_patch 0, experiment 0, grep 0, read 0, run 0 |
| 4 | probe_humanize | base | True | 5 | 6 | 1 | 0 | 47801 | 39168 | 8633 | 536 | 16.996 | 0.152298 | apply_patch 1, experiment 1, grep 1, read 2, run 1 |
| 5 | probe_humanize | trial | True | 5 | 6 | 1 | 0 | 50500 | 43136 | 7364 | 455 | 15.679 | 0.139526 | apply_patch 1, experiment 1, grep 1, read 2, run 1 |
| | Change | | | 0 | 0 | 0 | 0 | 2699 | 3968 | -1269 | -81 | -1.317 | -0.012772 | apply_patch 0, experiment 0, grep 0, read 0, run 0 |
