# Automatic local memory across processes

**Keep as a local pilot.** The [implementation](../../evals/memory/README.md)
learned from execution events without manual log processing. The evidence
does not establish speed or cost savings. Standard LCA is unchanged.

The [previous selector study](2026-12-14-astra63-vkselect.md) used a frozen
index. Its trial3 response four hit an unresolved _serverAssert when calling
sdswrite, and the subsequent test edit and rerun succeeded. This study
tested whether separate sessions could generate and reuse that record.

The [initial registration](../../evals/theories/frozen/astra63_vklife_1214.json)
stopped on an invalid Lua newline in the external driver, before the first
request. No model usage occurred. The [fresh registration](../../evals/theories/frozen/astra63_vklife2_1214.json)
used corrected syntax and a new seed. Frozen trees, scripts, compiler output,
provider requests, responses, independent grades and hashes remain under
~/.local/state/lca/experiments/astra63-vklife-1214 and astra63-vklife2-1214.

Each coding cell started with a clean private state directory. Two scripted
LCA sessions in separate Lua processes called real tools. Each failed to link
a two-source standalone C test, edited the test to stop calling sdswrite,
then built and ran successfully. One used a normal command and the other
attached the check to its patch. No note appeared in either warm-up. A third
scripted process confirmed retrieval. We restored and hashed the fixture before
the live call. The identical setup ran for both arms. The control did not load
the pilot on the live task. Offline preparation took 0.39–0.42 seconds per
checkout with zero model calls. This demonstrates persistence and transfer,
not the natural frequency of recoveries in user sessions.

Both live trial requests started with exactly one matching note, adding 30
tokens each. No stock or arithmetic request received a note. All six original
and independent grades passed. Four fixes passed scope and hidden checks,
and all regressions compiled, detected the original and passed on the fix.

**Verification exception.** In trial2 (stock sdsmapchars) the agent included
a check on an edit alongside an explicit run. Only the explicit run against
the original executed. The final claim of a successful fixed run and diff
check was unsupported by its tool results. Independent grading and a separate
git diff --check on the retained checkout passed. Do not count the stock
trajectory as having completed all requested verification. The other three
coding trajectories ran the fixed test and diff check. No live run had a linker
failure. The control had no opportunity to demonstrate a reduction.

Coding sums for stock → pilot were 10 → 10 responses, 21 → 21 tools,
115,363 → 120,272 input, 19,363 → 20,176 uncached, 2,612 → 2,440 output,
65.895 → 55.276 seconds, and 0.420230 → 0.423856 proxy. Only one pair per
task ran, both in the same file. The elapsed difference mainly came from the
map pair. No rollout. Future validation needs naturally occurring recoveries,
unrelated requests and complete command verification in both arms.

Rows subtract stock from pilot. Arithmetic and scripted preparation are
excluded from coding totals. Proxy weights per million are 10/1/50 for
uncached input, cached input and output.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 5.174 | 0.04274 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7707 | 3840 | 3867 | 5 | 4.071 | 0.04276 |  |
| | Change | | | 0 | 0 | 0 | 0 | -2 | 0 | -2 | 0 | 1.103 | -2e-05 |  |
| 2 | valkey_sds_map | base | True | 5 | 11 | 1 | 0 | 56208 | 46848 | 9360 | 1304 | 37.031 | 0.205648 | apply_patch 2, find 1, grep 3, read 2, run 3 |
| 3 | valkey_sds_map | trial | True | 5 | 10 | 0 | 0 | 59177 | 49408 | 9769 | 1170 | 27.846 | 0.205598 | apply_patch 2, find 1, grep 2, read 2, run 3 |
| | Change | | | 0 | -1 | -1 | 0 | 2969 | 2560 | 409 | -134 | -9.185 | -5e-05 | apply_patch 0, find 0, grep -1, read 0, run 0 |
| 4 | valkey_sds_slice | trial | True | 5 | 11 | 1 | 0 | 61095 | 50688 | 10407 | 1270 | 27.43 | 0.218258 | apply_patch 2, find 1, grep 2, read 2, run 4 |
| 5 | valkey_sds_slice | base | True | 5 | 10 | 0 | 0 | 59155 | 49152 | 10003 | 1308 | 28.864 | 0.214582 | apply_patch 2, find 1, grep 3, read 1, run 3 |
| | Change | | | 0 | 1 | 1 | 0 | 1940 | 1536 | 404 | -38 | -1.434 | 0.003676 | apply_patch 0, find 0, grep -1, read 1, run 1 |
