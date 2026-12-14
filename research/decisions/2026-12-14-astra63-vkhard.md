# Model recall on conversational edge cases

**Do not roll out this version.** The [registered comparison](../../evals/theories/frozen/astra63_vkhard_1214.json)
met its retrieval objective and missed its response guardrail. The model
selected project history correctly on 6/6 requests and the Lua selector on
0/6. These were three paraphrases deliberately targeting [known rule errors](2026-12-14-astra63-vkchat.md)
21, 33 and 39, each repeated twice. This cannot estimate everyday accuracy.

Both arms used LCA d9d7044 and Astra 6.3 high priority with the same Valkey
fixtures and dependency checks. The [recall prototype](2026-12-14-astra63-vkpick.md)
offered the same three titles. Both arms received the seeded conversation
on the fix and the Lua selector also got the preceding assistant text.
Each pair reversed arm order on repeat. We audited actual outgoing requests
and independently regraded all 16 runs including four arithmetic controls.

| Request | Desired note | Lua turns | Model turns | Lua proxy | Model proxy |
|---|---|---|---|---:|---:|
| Follow-up approving the substring fix | SDS linking | 5, 5 | 6, 6 | 0.4548 | 0.5314 |
| Suggest a repair without editing | None | 3, 2 | 3, 3 | 0.1980 | 0.2613 |
| Replace a sentence about null bytes in README | None | 3, 3 | 3, 3 | 0.1725 | 0.1753 |

Trial5 and trial14 requested only m2 in batch one with two successful greps.
Both received it in the second request. Neither arm encountered linker errors.
All four repairs used stack fixtures and passed the scope, hidden, regression,
compile and diff checks. The extra rounds came during verification. Trial5
split original and fixed execution. Trial14 initially tested Git HEAD, which
did not contain the injected defect, then recovered. The independent grader
used the buggy starting file. The read-only answers identified the correct
bytes, cause and repair. All README runs made exactly the requested change.
No arithmetic run saw the tool. The model arm added 26–58 initial tokens per
non-control request. There is no evidence here that the extra tool directly
caused the additional verification work.

Excluding arithmetic, Lua → model totals were 21 → 24 responses (limit 22),
34 → 35 tools, 229697 → 266557 input (+16.0%), 48449 → 55869 uncached,
3190 → 3970 output (+24.5%), 111.16 → 132.76 seconds (+19.4%) and
0.825238 → 0.967878 proxy (+17.3%). No pair saved a response. Pairwise
proxy changes ranged from +0.00086 to +0.063128. These short artificial
tasks test routing where a missed warning may be harmless. Future evaluations
should measure repeated failures avoided on builds where advice changes the
outcome and separately measure ordinary conversations.

Rows subtract Lua from model. Proxy rates per million uncached, cached and
generated tokens are 10/1/50. Local evidence including both drivers, prompts,
seed context, scripts, manifests, hashes, trajectories, requests and regrades
is in ~/.local/state/lca/experiments/astra63-vkhard-1214/.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7707 | 3840 | 3867 | 5 | 3.624 | 0.04276 |  |
| 1 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 2.701 | 0.04274 |  |
| | Change | | | 0 | 0 | 0 | 0 | -2 | 0 | -2 | 0 | -0.923 | -2e-05 |  |
| 2 | valkey_sds_map | base | True | 3 | 3 | 0 | 0 | 29476 | 28288 | 1188 | 276 | 16.079 | 0.053968 | grep 2, read 1 |
| 3 | valkey_sds_map | trial | True | 3 | 3 | 0 | 0 | 29507 | 22912 | 6595 | 317 | 17.383 | 0.104712 | grep 2, read 1 |
| | Change | | | 0 | 0 | 0 | 0 | 31 | -5376 | 5407 | 41 | 1.304 | 0.050744 | grep 0, read 0 |
| 4 | valkey_sds_slice | base | True | 5 | 12 | 2 | 0 | 66368 | 54272 | 12096 | 1307 | 33.184 | 0.240582 | apply_patch 2, find 1, grep 3, read 2, run 4 |
| 5 | valkey_sds_slice | trial | True | 6 | 12 | 1 | 0 | 74294 | 61824 | 12470 | 1350 | 37.711 | 0.254024 | apply_patch 2, grep 3, read 1, recall 1, run 5 |
| | Change | | | 1 | 0 | -1 | 0 | 7926 | 7552 | 374 | 43 | 4.527 | 0.013442 | apply_patch 0, find -1, grep 0, read -1, recall 1, run 1 |
| 6 | valkey_sds_readme | base | True | 3 | 3 | 1 | 0 | 28219 | 22400 | 5819 | 114 | 8.959 | 0.08629 | apply_patch 1, grep 1, run 1 |
| 7 | valkey_sds_readme | trial | True | 3 | 3 | 1 | 0 | 28300 | 22400 | 5900 | 115 | 8.832 | 0.08715 | apply_patch 1, grep 1, run 1 |
| | Change | | | 0 | 0 | 0 | 0 | 81 | 0 | 81 | 1 | -0.127 | 0.00086 | apply_patch 0, grep 0, run 0 |
| 8 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 2.419 | 0.04273 |  |
| 9 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7703 | 3840 | 3863 | 5 | 2.483 | 0.04272 |  |
| | Change | | | 0 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | -0.064 | 1e-05 |  |
| 10 | valkey_sds_map | trial | True | 3 | 3 | 0 | 0 | 29417 | 16896 | 12521 | 289 | 12.091 | 0.156556 | grep 2, read 1 |
| 11 | valkey_sds_map | base | True | 2 | 2 | 0 | 0 | 20010 | 7680 | 12330 | 261 | 9.371 | 0.14403 | grep 2 |
| | Change | | | 1 | 1 | 0 | 0 | 9407 | 9216 | 191 | 28 | 2.72 | 0.012526 | grep 0, read 1 |
| 12 | valkey_sds_readme | trial | True | 3 | 3 | 1 | 0 | 28430 | 22400 | 6030 | 108 | 9.192 | 0.0881 | apply_patch 1, grep 1, run 1 |
| 13 | valkey_sds_readme | base | True | 3 | 3 | 1 | 0 | 28216 | 22400 | 5816 | 112 | 13.051 | 0.08616 | apply_patch 1, grep 1, run 1 |
| | Change | | | 0 | 0 | 0 | 0 | 214 | 0 | 214 | -4 | -3.859 | 0.00194 | apply_patch 0, grep 0, run 0 |
| 14 | valkey_sds_slice | trial | True | 6 | 11 | 0 | 0 | 76609 | 64256 | 12353 | 1791 | 47.551 | 0.277336 | apply_patch 2, grep 3, read 2, recall 1, run 3 |
| 15 | valkey_sds_slice | base | True | 5 | 11 | 2 | 0 | 57408 | 46208 | 11200 | 1120 | 30.52 | 0.214208 | apply_patch 2, find 1, grep 3, read 1, run 4 |
| | Change | | | 1 | 0 | -2 | 0 | 19201 | 18048 | 1153 | 671 | 17.031 | 0.063128 | apply_patch 0, find -1, grep 0, read 1, recall 1, run -1 |
