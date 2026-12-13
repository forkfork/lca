# Returning current source after a stale edit

**Advance to validation only.** The [screen](../../evals/theories/frozen/astra63_staleview_1213.json) seeded a stale function from the Valkey trial in each of two independent requests (sdstrim and memtoull). The host inserted a comment. Both arms rejected the first patch. The candidate returned the current function from the same file read and renewed the whole-file digest. Each retry kept the external change and passed cumulative checks. All six cells including arithmetic passed independent regrading. An offline second change also triggered rejection.

Across the two coding requests this saved one response per task (8 → 6 total), removed both inspections and reduced tool calls from 8 to 6. Input fell from 79,641 to 60,245, uncached input from 13,721 to 13,525, and output rose from 833 to 904. Summed driver time fell from 28.630s to 24.373s and estimated cost from 0.24478 to 0.22717 at 10/1/50 per million uncached/cached/output tokens.

These tasks guarantee a collision. They cannot estimate its frequency or the benefit across ordinary sessions. Keep these results separate from the memory trial. Next test naturally occurring conflicts and ambiguous or missing functions before enabling this behavior.

Evidence in `~/.local/state/lca/experiments/astra63-staleview-1213/` includes study.py, evidence.lua, analyze.py, frozen sources and per-cell grades.

| Cell.turn | Arm | Task | Hints | Responses | Tools | Inspections | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7731 | 3840 | 3891 | 5 | 2.115 | 0.043 |  |
| 1.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7733 | 3840 | 3893 | 5 | 2.755 | 0.04302 |  |
| | | Change | | 0 | 0 | 0 | -2 | 0 | -2 | 0 | -0.64 | -2e-05 | |
| 2.1 | base | stale_4 | 1 | 4 | 4 | 1 | 39345 | 32768 | 6577 | 468 | 14.715 | 0.121938 | apply_patch 2, grep 1, run 1 |
| 3.1 | verify | stale_4 | 1 | 3 | 3 | 0 | 29433 | 22912 | 6521 | 521 | 12.923 | 0.114172 | apply_patch 2, run 1 |
| | | Change | | -1 | -1 | -1 | -9912 | -9856 | -56 | 53 | -1.792 | -0.007766 | |
| 4.1 | base | stale_6 | 1 | 4 | 4 | 1 | 40296 | 33152 | 7144 | 365 | 13.915 | 0.122842 | apply_patch 2, grep 1, run 1 |
| 5.1 | verify | stale_6 | 1 | 3 | 3 | 0 | 30812 | 23808 | 7004 | 383 | 11.45 | 0.112998 | apply_patch 2, run 1 |
| | | Change | | -1 | -1 | -1 | -9484 | -9344 | -140 | 18 | -2.465 | -0.009844 | |
