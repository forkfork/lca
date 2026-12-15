# Validating a single progress-update rule

[Registration](../../evals/theories/frozen/astra63_trimvalid_1215.json) ·
[Candidate](../archive/2026-12-15-prompts/trim-updates.txt) ·
[Prior screen](2026-12-15-trim-updates.md)

In trim-1215/cell3 response 5, the candidate combined the CLI change and
verification. The control in cell2 split them across responses 5 and 6.
Both gave grounded updates throughout. The control was unusually expensive.
This study tests whether two overlapping instructions can be maintained
as one without losing communication or making work materially harder.

## Design

The candidate drops an example and combines opening, evidence and style
rules. Planning, batching, verification and tool definitions are unchanged.
No user settings, new decisions or runtime branches. The engines differ
only in lua/agent/system_prompt.lua. LCA fcc3639, Astra 6.3 high reasoning,
priority service, normal history. One user turn per cell.

Two randomized blocks (seed 4167), adjacent arms reversed in block two.
Each fresh workspace starts from the same task fixture. Checkout, Valkey
and policy are new to this candidate. Orders repeats the original screen.
Arithmetic measures opening overhead and is excluded from workload totals.
The independent checks cover checkout cache reuse and reproduction,
Valkey compilation and a regression that catches the original C bug,
policy table preservation and surgical changes, and orders migration,
hidden behavior and immutable tests. The Python preflight passed 179 tests.
All four coding graders accepted reference fixes and rejected broken fixtures.

Evidence lives under ~/.local/state/lca/experiments/trimvalid-1215.
SHA-256 of hashes is
`cd5477d9c08edc63a94dfd026418f4b9a61c3f03a5fa7c64614aa9e1ba304472`.

## Decision

Adopt the single rule. All 20 cells passed independent checks, including
verification after edits. Regrading copies reproduced every original grade.
Outgoing requests matched the registered model, prompt arms and tool set.
Runtime suffixes matched after normalizing workspace paths. Simple opening
input fell 171 and 174 tokens, clearing the 100-token minimum both times.

| Coding task | Current gross | Merged gross | Change | Responses current → merged | Tools current → merged |
|---|---:|---:|---:|---:|---:|
| Checkout | 97,182 | 94,608 | −2.65% | 10 → 10 | 25 → 24 |
| Policy | 78,579 | 68,490 | −12.84% | 9 → 8 | 14 → 14 |
| Orders | 266,590 | 261,624 | −1.86% | 13 → 13 | 63 → 63 |
| Valkey | 118,291 | 105,999 | −10.39% | 10 → 9 | 20 → 16 |
| Total | 560,642 | 530,721 | −5.34% | 42 → 40 | 122 → 117 |

Pooled time fell from 291.102 to 281.040 seconds (−3.46%). Proxy fell
from $2.121675 to $2.029721 (−4.33%). The full experiment including
controls cost an estimated $4.354. Gross fell 6.74% then 4.09% by block.
All were inside the pooled tolerances (+5% gross, +15% time, +10% proxy).
No task exceeded +20% gross or one extra mean response. One-sided 95%
upper ratios using t(3) on four task means of paired log ratios were
0.995 for gross and 1.046 for elapsed, below 1.10 and 1.20 respectively.

All coding runs opened with a concrete question or check. Public text
appeared in 33/34 current and 28/32 merged nonfinal responses (90.2%
relative coverage, above the 80% floor). The four silent merged responses
were verification on both Valkey runs, orders verification and a policy
edit with attached verification. Investigation updates still identified
the observed checkout price and the transaction used to serialize orders.
Review found no unsupported completion claims or redundant loops.

Orders saved much less than the initial 21.6% screen result. Both arms
took six then seven responses. Valkey saved a response in the first pair
by combining source inspection with discovery, then tied on responses in
the second. Policy saved a response only in the second pair when the
control split search and reading. Small changes in batching can outweigh
the static saving. Four tasks with two repeats support this simplification
but provide a limited estimate of future savings. Hosted search, long
multi-turn sessions and compaction were outside this test.

## Paired evidence

Base is current and trial is merged. Differences are trial minus base.
Updates count nonempty public text on nonfinal responses (slots).
Gross includes cached input. Proxy assumes $10/$1/$50 per million
uncached input, cached input and output tokens. Billing may differ.

| Task | Arm | Grade | responses | tools | updates | slots | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7541 | 3840 | 5 | 7546 | 2.317 | 0.0411 |  |
| 1 simple_prompt | base | True | 1 | 0 | 0 | 0 | 7712 | 3840 | 5 | 7717 | 3.319 | 0.04281 |  |
| Difference | | | 0 | 0 | 0 | 0 | -171 | 0 | 0 | -171 | -1.002 | -0.00171 | |
| 2 ambiguous_bug_investigation | base | True | 5 | 12 | 4 | 4 | 47281 | 40150 | 993 | 48274 | 25.051 | 0.16111 | apply_patch 2, find 2, read 6, run 2 |
| 3 ambiguous_bug_investigation | trial | True | 5 | 12 | 4 | 4 | 46334 | 39413 | 969 | 47303 | 29.161 | 0.157073 | apply_patch 2, find 2, read 6, run 2 |
| Difference | | | 0 | 0 | 0 | 0 | -947 | -737 | -24 | -971 | 4.11 | -0.004037 | |
| 4 valkey_util | base | True | 5 | 10 | 4 | 4 | 57029 | 47264 | 1657 | 58686 | 33.615 | 0.227764 | apply_patch 2, find 1, grep 3, read 2, run 2 |
| 5 valkey_util | trial | True | 4 | 7 | 2 | 3 | 45334 | 36129 | 1319 | 46653 | 27.656 | 0.194129 | apply_patch 2, find 1, grep 2, run 2 |
| Difference | | | -1 | -3 | -2 | -1 | -11695 | -11135 | -338 | -12033 | -5.959 | -0.033635 | |
| 6 multi_location_edit | trial | True | 4 | 7 | 3 | 3 | 33763 | 28230 | 506 | 34269 | 16.588 | 0.10886 | apply_patch 1, find 2, grep 1, read 2, run 1 |
| 7 multi_location_edit | base | True | 4 | 7 | 3 | 3 | 34602 | 28835 | 526 | 35128 | 15.337 | 0.112805 | apply_patch 1, find 2, grep 1, read 2, run 1 |
| Difference | | | 0 | 0 | 0 | 0 | -839 | -605 | -20 | -859 | 1.251 | -0.003945 | |
| 8 multifile_order_cancellation_fixed_tests | base | True | 6 | 31 | 5 | 5 | 117589 | 91918 | 3789 | 121378 | 66.814 | 0.538078 | apply_patch 10, find 2, grep 1, read 16, run 1, update_plan 1 |
| 9 multifile_order_cancellation_fixed_tests | trial | True | 6 | 31 | 5 | 5 | 113936 | 89957 | 3542 | 117478 | 62.66 | 0.506847 | apply_patch 10, find 2, grep 1, read 16, run 1, update_plan 1 |
| Difference | | | 0 | 0 | 0 | 0 | -3653 | -1961 | -247 | -3900 | -4.153 | -0.031231 | |
| 10 simple_prompt | base | True | 1 | 0 | 0 | 0 | 7714 | 0 | 5 | 7719 | 2.017 | 0.07739 |  |
| 11 simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7540 | 3840 | 5 | 7545 | 2.567 | 0.04109 |  |
| Difference | | | 0 | 0 | 0 | 0 | -174 | 3840 | 0 | -174 | 0.551 | -0.0363 | |
| 12 ambiguous_bug_investigation | trial | True | 5 | 12 | 4 | 4 | 46340 | 39444 | 965 | 47305 | 24.049 | 0.156654 | apply_patch 2, find 2, read 6, run 2 |
| 13 ambiguous_bug_investigation | base | True | 5 | 13 | 4 | 4 | 47801 | 40413 | 1107 | 48908 | 25.852 | 0.169643 | apply_patch 2, find 2, read 6, run 2, update_plan 1 |
| Difference | | | 0 | -1 | 0 | 0 | -1461 | -969 | -142 | -1603 | -1.803 | -0.012989 | |
| 14 multi_location_edit | base | True | 5 | 7 | 4 | 4 | 42898 | 37341 | 553 | 43451 | 19.092 | 0.120561 | apply_patch 1, find 2, grep 1, read 2, run 1 |
| 15 multi_location_edit | trial | True | 4 | 7 | 2 | 3 | 33783 | 28279 | 438 | 34221 | 15.537 | 0.105219 | apply_patch 1, find 2, grep 1, read 2, run 1 |
| Difference | | | -1 | 0 | -2 | -1 | -9115 | -9062 | -115 | -9230 | -3.555 | -0.015342 | |
| 16 multifile_order_cancellation_fixed_tests | trial | True | 7 | 32 | 5 | 6 | 140143 | 114200 | 4003 | 144146 | 72.12 | 0.57378 | apply_patch 10, find 2, read 18, run 1, update_plan 1 |
| 17 multifile_order_cancellation_fixed_tests | base | True | 7 | 32 | 5 | 6 | 141499 | 115752 | 3713 | 145212 | 69.42 | 0.558872 | apply_patch 10, find 2, read 18, run 1, update_plan 1 |
| Difference | | | 0 | 0 | 0 | 0 | -1356 | -1552 | 290 | -1066 | 2.7 | 0.014908 | |
| 18 valkey_util | trial | True | 5 | 9 | 3 | 4 | 57751 | 47789 | 1595 | 59346 | 33.269 | 0.227159 | apply_patch 2, find 1, grep 2, read 2, run 2 |
| 19 valkey_util | base | True | 5 | 10 | 4 | 4 | 57896 | 47952 | 1709 | 59605 | 35.922 | 0.232842 | apply_patch 2, find 1, grep 3, read 1, run 3 |
| Difference | | | 0 | -1 | -1 | 0 | -145 | -163 | -114 | -259 | -2.653 | -0.005683 | |
