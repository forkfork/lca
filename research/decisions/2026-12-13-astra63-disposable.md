# Retiring search snippets after edits

**Drop the per-edit rewrite.** The [registered screen](../../evals/theories/frozen/astra63_disposable_1213.json) missed its input, response, cache, time and proxy limits. Astra 6.3 high priority, one pair per task. Both arms passed all six original and independent grades. No installed change.

The prototype replaced earlier successful tagged grep output with file, snapshot and range references only after a successful patch in the same turn. It copied outgoing messages, preserving full history on disk and in session. Unlike the earlier ledger eviction and state-only trials it retained instructions, reads, failed calls, assistant messages and verification results. The offline test covered prior turns, failed patches and retention. Outgoing audits found four retired searches on Valkey and three on Python. No arm repeated identical inspection arguments.

- Valkey vk3 removed 7,038 characters on request four, when cached input dropped from 12,416 to 9,216. Both standalone builds failed to link _serverAssert because of the test implementation selected before the first rewrite. The model repaired the test, checked the diff, passed against the fix and reproduced failure on original code. The extra work counts, but cannot be attributed to trimming. The report script's consecutive-shell warnings include checks against different source versions.
- Python vk4 and vk5 both ran 36 tests after fixing chunking, observed the windowing failure, then passed after the second fix. The treatment skipped a planning response before any rewrite. Despite 18.2% lower gross input, uncached input rose 36.4% and proxy rose 8.2%. Cached input stayed at 8,192 from requests two to five. Editing earlier input risks invalidating later cache entries.

Coding totals increased from 11 to 13 responses, 19 to 26 tools, 124,917 to 160,142 input tokens (+28.2%), 21,493 to 32,526 uncached (+51.3%), 2,422 to 2,857 output, 56.134 to 69.129 seconds and 0.439454 to 0.595726 proxy (+35.6%). These short runs do not settle whether retiring results during an already-required compaction helps longer tasks.

Evidence under `~/.local/state/lca/experiments/astra63-disposable-1213` includes frozen trees, launch manifest, offline tests, requests, responses, workspaces, original grades and independent regrades. Rows follow launch order. Verify denotes the prototype. Change subtracts base. Input includes cache hits. Proxy weights per million are 10 uncached, 1 cached and 50 output.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 5 | 1.824 | 0.04267 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7696 | 3840 | 3856 | 5 | 1.791 | 0.04265 |  |
| | | Change | 0 | 0 | 0 | 2 | 0 | 2 | 0 | 0.033 | 2e-05 | |
| 2 | base | valkey_sds | 5 | 10 | 2 | 63469 | 51968 | 11501 | 1653 | 35.053 | 0.249628 | grep 3, find 1, run 2, read 2, apply_patch 2 |
| 3 | verify | valkey_sds | 8 | 18 | 6 | 109903 | 91008 | 18895 | 2209 | 51.481 | 0.390408 | grep 4, find 1, run 6, read 4, apply_patch 3 |
| | | Change | 3 | 8 | 4 | 46434 | 39040 | 7394 | 556 | 16.428 | 0.14078 | |
| 4 | base | combined | 6 | 9 | 2 | 61448 | 51456 | 9992 | 769 | 21.081 | 0.189826 | grep 3, update_plan 1, apply_patch 2, run 2, read 1 |
| 5 | verify | combined | 5 | 8 | 2 | 50239 | 36608 | 13631 | 648 | 17.648 | 0.205318 | grep 3, apply_patch 2, run 2, read 1 |
| | | Change | -1 | -1 | 0 | -11209 | -14848 | 3639 | -121 | -3.433 | 0.015492 | |
