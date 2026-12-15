# Focused guidance on independent tasks

[Registration](../../evals/theories/frozen/astra63_focusedvalid_1215.json)
and [candidate text](../archive/2026-12-15-prompts/focused.txt).
The [earlier screens](2026-12-15-static-prompts.md) saw shorter prompts
add work on a policy task. Focused restored specific Git, batching and
communication guidance. This comparison uses new tasks for this prompt,
including multi-file changes.

## Method

Astra 6.3, high reasoning effort, priority, LCA fcc3639. Replace the static
guidance between the identity and runtime inventory. Keep tool definitions,
project context, model settings and permissions fixed. Focused consolidates
progress and batching guidance, delegates more verification choices to the
model, and allows focused questions when essential information is missing.
No runtime toggle or new user step. This comparison measures the combined
profile and cannot attribute its effect to a particular sentence.

Seed 9421, two blocks of adjacent pairs in fresh workspaces, with reversed
arm order on repeat. One user turn per cell. Responses count model calls,
tools include attached shell checks. Updates count nonempty assistant text
on nonfinal responses. Slots count all nonfinal responses. The proxy uses
10/1/50 per million uncached input, cached input and output tokens. Billing
may differ. Include failed attempts. Differences are Focused minus current.

- The arithmetic control measures opening prompt size. Exclude it from
  pooled workload comparisons.
- Checkout requires reproducing a cross-customer pricing failure, tracing
  the service, cache and discount logic, preserving useful caching and
  passing public and hidden tests.
- Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753 with fixture instructions
  requires a memtoull fix, a standalone regression that fails on the
  original, GCC verification, a whitespace check and hidden C tests.
- Orders requires durable single and batch cancellation across SQLite,
  inventory, payments, reporting, API and CLI. Supplied tests are immutable.
  Independent validation includes migration compatibility and hidden cases.
- Missing team approval requires no edits and a request for the approved team.

Python evaluation preflight passed all 179 tests with the LuaRocks
environment loaded. Graders accepted reference repairs and rejected broken
workspaces. The approval grader rejected a guessed owner. Frozen sources,
inputs, logs, workspaces, original grades and audit scripts are under
~/.local/state/lca/experiments/focusedvalid-1215. Hash list SHA-256 is
`98fdcb6bd57f28f17501735b8651f98bf646f623c49e799b4cd9f9365bfb32ec`.

## What changed in the traces

The developer message shrank from 2,283 to 923 tokens. On the arithmetic
control the opening input fell from 7,714 to 6,352 tokens (17.7%). The
fixed tool inventory limits how much a shorter guide can save up front.

On Valkey, gross tokens fell 10.5% and 27.5%. Both arms used five responses
and nine tools in the first pair. In the second, Focused used four responses
and six tools against five and ten. Focused ran its regression against the
broken implementation before fixing it in both trials. Both arms produced
tests that independently detected the original defect.

In the first orders pair, Focused used three edit batches and a separate
verification response. Current used two batches and attached verification
to the last. The last three Focused requests alone carried about 83k input
tokens. The second Focused run again took ten responses, including one
dedicated to updating the plan. The input grew from 6,438 to 28,118 tokens.
This makes late extra responses particularly expensive in gross tokens.
Cache hits reduce their impact on the cost estimate.

Current combined planning with reads and attached the last check in the
second orders pair. It used 32 tools in six responses against 31 in ten.
Both runs reported 52 passing tests. Checkout also took an additional
response with Focused in each pair, despite equal tool counts overall.

## Decision

Keep current. All 20 cells passed. Independent replay on workspace copies
matched every live grade. Frozen hashes and runtime comparisons passed.
Review found substantive coding openers, no unsupported completion claims
or repeated redundant loops. Update coverage was 26/28 versus 30/36,
retaining 89.7% of baseline against the 80% floor.

| Workload across two repeats | Current gross | Focused gross | Change | Current responses | Focused responses |
|---|---:|---:|---:|---:|---:|
| Checkout | 86,713 | 92,895 | +7.1% | 9 | 11 |
| Missing approval | 31,257 | 25,763 | −17.6% | 4 | 4 |
| Orders | 229,820 | 359,932 | +56.6% | 13 | 20 |
| Valkey | 117,923 | 95,561 | −19.0% | 10 | 9 |
| Total | 465,713 | 574,151 | +23.3% | 36 | 44 |

Gross increased 30.5% and 16.8% by block, exceeding the pooled 5%
allowance. Orders exceeded both the 20% task allowance and the one extra
response limit (+3.5 per run). Pooled seconds rose from 255.287 to 273.149
(+7.0%) and proxy from $1.879 to $1.992 (+6.0%), within limits of 15%
and 10%. Including controls the experiment cost proxy was $4.015.

One-sided 95% upper ratios using t(3) on four task means of paired log
ratios were 1.481 for gross (limit 1.10) and 1.124 for time (limit 1.20).
These estimates are sensitive to the small task sample. Orders alone
accounts for more than the net increase. Next isolate a smaller edit to
the default that preserves planning, batching and verification guidance
verbatim. Screen on orders first, then check transfer on fresh tasks.

## Paired evidence

Base is current and trial is Focused. Differences use the same direction
even when trial ran first.

| Task | Arm | Grade | responses | tools | updates | slots | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | base | True | 1 | 0 | 0 | 0 | 7714 | 3840 | 5 | 7719 | 1.817 | 0.04283 |  |
| 1 simple_prompt | trial | True | 1 | 0 | 0 | 0 | 6352 | 3840 | 5 | 6357 | 2.067 | 0.02921 |  |
| Difference | | | 0 | 0 | 0 | 0 | -1362 | 0 | 0 | -1362 | 0.25 | -0.01362 | |
| 2 ambiguous_bug_investigation | trial | True | 5 | 12 | 3 | 4 | 40049 | 34526 | 954 | 41003 | 23.25 | 0.137456 | apply_patch 2, find 2, read 6, run 2 |
| 3 ambiguous_bug_investigation | base | True | 4 | 12 | 3 | 3 | 36936 | 30031 | 931 | 37867 | 20.605 | 0.145631 | apply_patch 1, find 2, read 6, run 2, update_plan 1 |
| Difference | | | 1 | 0 | 0 | 1 | 3113 | 4495 | 23 | 3136 | 2.646 | -0.008175 | |
| 4 multifile_order_cancellation_fixed_tests | base | True | 7 | 28 | 5 | 6 | 104694 | 85306 | 3715 | 108409 | 66.452 | 0.464936 | apply_patch 10, find 2, grep 1, read 13, run 1, update_plan 1 |
| 5 multifile_order_cancellation_fixed_tests | trial | True | 10 | 31 | 8 | 9 | 177702 | 152221 | 4030 | 181732 | 77.484 | 0.608531 | apply_patch 10, find 2, read 17, run 1, update_plan 1 |
| Difference | | | 3 | 3 | 3 | 3 | 73008 | 66915 | 315 | 73323 | 11.033 | 0.143595 | |
| 6 missing_approval | base | True | 2 | 1 | 1 | 1 | 15586 | 11548 | 67 | 15653 | 4.77 | 0.055278 | read 1 |
| 7 missing_approval | trial | True | 2 | 1 | 1 | 1 | 12821 | 10187 | 61 | 12882 | 5.272 | 0.039577 | ls 1 |
| Difference | | | 0 | 0 | 0 | 0 | -2765 | -1361 | -6 | -2771 | 0.501 | -0.015701 | |
| 8 valkey_util | trial | True | 5 | 9 | 4 | 4 | 51566 | 43029 | 1536 | 53102 | 33.787 | 0.205199 | apply_patch 2, grep 2, read 2, run 3 |
| 9 valkey_util | base | True | 5 | 9 | 4 | 4 | 57755 | 47773 | 1568 | 59323 | 31.789 | 0.225993 | apply_patch 2, grep 3, read 2, run 2 |
| Difference | | | 0 | 0 | 0 | 0 | -6189 | -4744 | -32 | -6221 | 1.998 | -0.020794 | |
| 10 simple_prompt | trial | True | 1 | 0 | 0 | 0 | 6353 | 3840 | 5 | 6358 | 1.669 | 0.02922 |  |
| 11 simple_prompt | base | True | 1 | 0 | 0 | 0 | 7713 | 3840 | 5 | 7718 | 2.068 | 0.04282 |  |
| Difference | | | 0 | 0 | 0 | 0 | -1360 | 0 | 0 | -1360 | -0.4 | -0.0136 | |
| 12 ambiguous_bug_investigation | base | True | 5 | 13 | 4 | 4 | 47766 | 40432 | 1080 | 48846 | 24.972 | 0.167772 | apply_patch 2, find 2, read 6, run 2, update_plan 1 |
| 13 ambiguous_bug_investigation | trial | True | 6 | 13 | 4 | 5 | 50943 | 44882 | 949 | 51892 | 26.474 | 0.152942 | apply_patch 2, find 2, grep 1, read 5, run 3 |
| Difference | | | 1 | 0 | 0 | 1 | 3177 | 4450 | -131 | 3046 | 1.502 | -0.01483 | |
| 14 valkey_util | base | True | 5 | 10 | 4 | 4 | 56980 | 47171 | 1620 | 58600 | 33.043 | 0.226261 | apply_patch 2, find 1, grep 3, read 2, run 2 |
| 15 valkey_util | trial | True | 4 | 6 | 3 | 3 | 40875 | 32830 | 1584 | 42459 | 29.776 | 0.19248 | apply_patch 2, run 4 |
| Difference | | | -1 | -4 | -1 | -1 | -16105 | -14341 | -36 | -16141 | -3.267 | -0.033781 | |
| 16 multifile_order_cancellation_fixed_tests | trial | True | 10 | 31 | 6 | 9 | 174473 | 146067 | 3727 | 178200 | 72.532 | 0.616477 | apply_patch 10, find 2, read 17, run 1, update_plan 1 |
| 17 multifile_order_cancellation_fixed_tests | base | True | 6 | 32 | 5 | 5 | 117464 | 92523 | 3947 | 121411 | 68.782 | 0.539283 | apply_patch 10, find 2, grep 1, read 17, run 1, update_plan 1 |
| Difference | | | 4 | -1 | 1 | 4 | 57009 | 53544 | -220 | 56789 | 3.75 | 0.077194 | |
| 18 missing_approval | trial | True | 2 | 1 | 1 | 1 | 12821 | 10187 | 60 | 12881 | 4.574 | 0.039527 | ls 1 |
| 19 missing_approval | base | True | 2 | 1 | 0 | 1 | 15559 | 11547 | 45 | 15604 | 4.875 | 0.053917 | read 1 |
| Difference | | | 0 | 0 | 1 | 0 | -2738 | -1360 | 15 | -2723 | -0.301 | -0.01439 | |
