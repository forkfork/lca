# Selecting one historical build observation before the first response

**Advance to broader validation only.** The [registered screen](../../evals/theories/frozen/astra63_vkselect_1214.json)
passed its selection and cost limits. No default change. The [archived Lua
selector](../archive/vkselect-20261214/selector.lua) runs without additional
model calls. With LCA installed locally run
`lua5.5 research/archive/vkselect-20261214/test.lua` from the checkout.

In [vkrecall](2026-12-13-astra63-vkrecall.md) trial3 response four hit the
same sdswrite linker failure documented in vkfirstgrep trials 2, 10 and 11.
We extracted the symbol pair from those three older runs and deduplicated
observations per session. A local fixture index mixed this real record with
900 synthetic command variants, 99 stale header or helper fingerprints and
one unconfirmed record. The index was frozen before launch. Only one record
contained a real lesson. This tests filtering, with limited evidence on ranking.

The selector hashes the first matching gcc command through the output flag,
checks the prompt for a path or function defined in the source, checks the
helper and corresponding header hashes and requires two observations.
It abstains on conflicting matches and emits at most one templated note
capped at 200 bytes. The cap is in bytes. Actual prompt deltas are measured
separately. Offline checks passed for duplicates, conflicts, changed helper
and header, unrelated prompt and another build. Loading the entire 268 KiB
JSON index took about 0.9 ms CPU per iteration locally over 100 warm loads.

All six Astra 6.3 high priority runs and independent grades passed. Outgoing
requests contained exactly one expected observation on each memory coding run,
zero on stock and arithmetic controls and no synthetic distractors. Initial
input increased by 26 tokens per coding task. Every fix passed scope, hidden
tests, standalone verification and diff checks. Each regression detected the
original injected defect.

* sdssubstr took 7 → 5 responses. Stock trial3 failed to link in response
  four and rewrote the test. Trial2 used a stack fixture immediately.
* sdsmapchars took 5 → 5. Both avoided link failures. Memory used 5,847
  more uncached input tokens and proxy rose from 0.206604 to 0.257464.
  The failed command in trial5 was the regression before fixing the bug.

Coding totals were 12 → 10 responses, 25 → 21 tools, 153,396 → 124,607 input,
23,476 → 26,943 uncached, 3,015 → 2,298 generated, 65.52 → 52.66 seconds
and 0.515430 → 0.481994 proxy. One pair per task in the same file cannot
establish repeatable savings. This compares against stock without memory.

Exploratory prompts exposed overmatching on explanations and style questions
about the file, and missed a bug report without a name. The parser assumes
a specific C layout and compiler command. Changes elsewhere in the build can
leave the record stale. Next test conversational prompts, unrelated work and
several genuine competing observations in the same build.

Rows subtract stock from trial. Proxy rates are 10/1/50 per million uncached
input, cached input and output tokens. Local evidence including setup.py,
test.lua, probe.lua, index, frozen drivers, hashes, requests and grades is in
`~/.local/state/lca/experiments/astra63-vkselect-1214/`.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 2.309 | 0.04274 |  |
| 1 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 1.996 | 0.04274 |  |
| | Change | | | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | -0.313 | 0.0 |  |
| 2 | valkey_sds_slice | trial | True | 5 | 10 | 0 | 0 | 62303 | 51200 | 11103 | 1246 | 29.538 | 0.22453 | apply_patch 2, find 1, grep 2, read 2, run 3 |
| 3 | valkey_sds_slice | base | True | 7 | 15 | 0 | 0 | 94379 | 80896 | 13483 | 1862 | 40.069 | 0.308826 | apply_patch 3, find 1, grep 4, read 3, run 4 |
| | Change | | | -2 | -5 | 0 | 0 | -32076 | -29696 | -2380 | -616 | -10.531 | -0.084296 | apply_patch -1, find 0, grep -2, read -1, run -1 |
| 4 | valkey_sds_map | base | True | 5 | 10 | 0 | 0 | 59017 | 49024 | 9993 | 1153 | 25.455 | 0.206604 | apply_patch 2, find 1, grep 3, read 1, run 3 |
| 5 | valkey_sds_map | trial | True | 5 | 11 | 2 | 0 | 62304 | 46464 | 15840 | 1052 | 23.117 | 0.257464 | apply_patch 2, find 1, grep 2, read 2, run 4 |
| | Change | | | 0 | 1 | 2 | 0 | 3287 | -2560 | 5847 | -101 | -2.338 | 0.05086 | apply_patch 0, find 0, grep -1, read 1, run 1 |
