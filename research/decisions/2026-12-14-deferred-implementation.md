# Implementing a deferred feature after compaction

[Screen registration](../../evals/theories/frozen/astra63_goalcode_1214.json)
and [candidate with unit test](../archive/2026-12-14-tool-output-checkpoints.patch).

The [verification study](2026-12-14-tool-output-checkpoints.md) showed a large
speed gain on order cancellation. Its baseline cell 17, response 3, spent
3,385 output tokens updating the handoff. A verification request alone
could succeed even if the handoff lost a future requirement.

## Design

We added a deferred feature to the first user message of each archived
trajectory. A shared first checkpoint precedes the remaining historical
work and a final go-ahead that omits the feature details. Each arm updates
the checkpoint independently and receives the same short continuation.
Only the concise arm switches prompts at 8 KiB of accumulated tool output.
Orders has two updates and shipping has one. Astra 6.3 ran at high
reasoning effort and priority on the frozen d9d7044 pilot.

- Orders must aggregate cancelled cents by customer and currency, including
  zero values and excluding other statuses. Existing reports must keep working.
- Shipping must reuse the existing price calculation, add a keyword-only
  remote option and return the surcharge separately. Hidden tests exercise
  both price boundaries, member exemptions and delegation.

The grader compares file hashes, runs independent hidden checks and the
existing suites, and checks the patch, verification command and reported
count. Preflight covered reference implementations, unmodified workspaces,
out-of-scope writes and missing verification. The shared first checkpoint
is accounted separately. The proxy charges 10/1/50 per million uncached
input, cached input and output tokens. Actual billing may differ.

Frozen scripts, sources, fixtures, hashes, requests, responses, grades and
workspaces are in ~/.local/state/lca/experiments/goalcode-1214.
The SHA-256 of the frozen hashes file is
`30f250bdba6fdeb123b14abe4fa9eed43e4914b2b50aee67d19bce80a39b40b5`.

## Decision

Advance to independent validation. All six runs passed. Offline regrading
reproduced the live results exactly. The frozen file hashes and outgoing
request checks passed. Both coding pairs happened to run baseline first.

| Coding totals excluding shared first checkpoint | Baseline | Concise | Change |
|---|---:|---:|---:|
| Elapsed seconds | 137.291 | 61.912 | −54.9% |
| Gross tokens | 125,176 | 104,624 | −16.4% |
| Cost proxy | 1.042712 | 0.685384 | −34.3% |
| Update output tokens | 7,708 | 2,125 | −72.4% |
| Model responses | 9 | 9 | 0 |
| Tool calls | 7 | 7 | 0 |

The orders pair saved 62.8% and shipping saved 21.4%. The shorter updates
retained the deferred requirements through the final summary. Shipping
produced identical source. Orders differed only in a local type annotation.
Each pair used the same reads, one patch and one successful verification
per arm. The updates took 114.821 versus 38.240 seconds. Work after the
updates took 22.470 versus 23.672 seconds.

Orders supplied 93% of time saved. These are new feature requests on two
previously studied histories, one pair each. They cannot resolve the
previous uncertainty about generalization. Next use independent histories
with multiple updates, changed requirements and counterbalanced order.
Keep the production default unchanged.

## Paired results

Differences are concise minus baseline. Shared setup is listed separately.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7711 | 3840 | 5 | 7716 | 2.818 | 0.0428 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.118 | 0.04282 |  |
| Difference | | | 0 | 0 | -2 | 0 | 0 | -2 | 0.7 | -2e-05 | |
| 2 cancel | base | True | 5 | 3 | 79648 | 35200 | 7140 | 86788 | 111.116 | 0.83668 | apply_patch 1, read 1, run 1 |
| 3 cancel | trial | True | 5 | 3 | 65540 | 27904 | 1853 | 67393 | 41.346 | 0.496914 | apply_patch 1, read 1, run 1 |
| Difference | | | 0 | 0 | -14108 | -7296 | -5287 | -19395 | -69.77 | -0.339766 | |
| 4 shipping | base | True | 4 | 4 | 37247 | 24832 | 1141 | 38388 | 26.174 | 0.206032 | apply_patch 1, read 2, run 1 |
| 5 shipping | trial | True | 4 | 4 | 36355 | 24320 | 876 | 37231 | 20.566 | 0.18847 | apply_patch 1, read 2, run 1 |
| Difference | | | 0 | 0 | -892 | -512 | -265 | -1157 | -5.609 | -0.017562 | |

Shared first checkpoints

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 cancel | shared | | 1 | 0 | 9169 | 3840 | 1642 | 10811 | 25.856 | 0.13923 | |
| 2 shipping | shared | | 1 | 0 | 6318 | 3840 | 636 | 6954 | 11.532 | 0.06042 | |
