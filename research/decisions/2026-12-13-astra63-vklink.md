# Recalling a standalone link failure

**Advance to fresh validation.** The [registered screen](../../evals/theories/frozen/astra63_vklink_1213.json)
met its reliability gate. No runtime change. This tested the value of a prior
observation on a repeated build. General retrieval across projects is untested.

The [previous comparison](2026-12-13-astra63-vkfirstgrep.md) recorded failed
standalone links in trial2, trial10 and trial11. In trial10 response four two
attempts failed, then response five replaced the test fixture and passed.
The external setup script counts each symbol pair once per trajectory, using
failed run results followed by a successful invocation containing the same
source arguments. It extracted this pair in three distinct runs. Only the
trial driver appended the following observation when the exact compile command
prefix was present in project guidance.

> Prior standalone build observation: linking sdswrite from src/sds.c into regression.c previously failed with an undefined reference to _serverAssert.

Fresh Astra 6.3 high priority runs used LCA d9d7044 and Valkey
8522802fe32a9b92231c3a1dbf1592aa5722c753. The grader rejected the original
and accepted a known fix under both phrasings. All six live grades and regrades
passed. We checked delivery on every request, compile and diff checks after
editing, change scope, hidden tests and the new regression on original and fixed
source. Only the standalone target was built.

* Alternate wording, trial2 and trial3, took five responses each. Both used
  stack data and SDS_TYPE_5. The treatment searched for a nonexistent header
  in response one. Its proxy cost rose 14.3%.
* Original wording, trial4 and trial5, took five responses with the note and
  six without. The control used sdswrite, hit the target linker failure in
  response four and changed its fixture in response five. The treatment used
  SDS_TYPE_5 immediately. Its proxy cost fell 17.5%.

Affected coding runs fell from 1/2 to 0/2 with no substitute linker errors.
Stock → trial totals were 11 → 10 responses, 22 → 19 tools, 138,809 → 128,069
input (−7.7%), 22,841 → 23,365 uncached (+2.3%), 3,643 → 3,393 generated
(−6.9%), 75.219 → 70.013 seconds (−6.9%) and 0.526528 → 0.508004 proxy
(−3.5%). The two prompts describe one defect. One avoided failure accounts
for the benefit. Test unrelated targets and stale observations before adoption.
A production implementation would need project and build identity, expiry
and separation of untrusted diagnostics from instructions.

Changes subtract stock from trial. Proxy rates are 10/1/50 per million
uncached input, cached input and output tokens. Local frozen drivers, setup,
manifests, hashes, requests, responses, trajectories and grades are under
`~/.local/state/lca/experiments/astra63-vklink-1213/`.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 2.062 | 0.04273 |  |
| 1 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 1.676 | 0.04273 |  |
| | Change | | | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | -0.386 | 0.0 |  |
| 2 | valkey_sds_alt | base | True | 5 | 10 | 0 | 0 | 58236 | 48256 | 9980 | 1667 | 33.828 | 0.231406 | apply_patch 2, find 1, grep 4, read 1, run 2 |
| 3 | valkey_sds_alt | trial | True | 5 | 9 | 0 | 0 | 66242 | 53888 | 12354 | 1740 | 34.155 | 0.264428 | apply_patch 2, find 1, grep 2, read 2, run 2 |
| | Change | | | 0 | -1 | 0 | 0 | 8006 | 5632 | 2374 | 73 | 0.327 | 0.033022 | apply_patch 0, find 0, grep -2, read 1, run 0 |
| 4 | valkey_sds | trial | True | 5 | 10 | 0 | 0 | 61827 | 50816 | 11011 | 1653 | 35.858 | 0.243576 | apply_patch 2, find 1, grep 3, read 2, run 2 |
| 5 | valkey_sds | base | True | 6 | 12 | 1 | 0 | 80573 | 67712 | 12861 | 1976 | 41.391 | 0.295122 | apply_patch 3, find 1, grep 2, read 3, run 3 |
| | Change | | | -1 | -2 | -1 | 0 | -18746 | -16896 | -1850 | -323 | -5.533 | -0.051546 | apply_patch -1, find 0, grep 1, read -1, run -1 |
