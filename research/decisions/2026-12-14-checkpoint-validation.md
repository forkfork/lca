# Repeated checkpoint validation

[Registered comparison](../../evals/theories/frozen/astra63_goalvalid_1214.json)
following the [Valkey screen](2026-12-14-valkey-checkpoint-screens.md).
The screen reduced an unusually long update from 2,648 generated tokens
to 910. This comparison asks whether the same prompt should apply to
all updates. It does not test duplicate removal.

## Design

LCA d9d7044, Astra 6.3 high priority. Two matched rounds on three fresh
local tasks and an arithmetic control. Adjacent arm order reversed on
repeat. Each coding pair shares one fresh live checkpoint. Both arms then
independently generate two further forced checkpoints before resuming in
a real local tool session. Only the update instruction changes. Earlier
conversation stages are scripted. There is no goal reminder or assistant
status protocol. The first summary and arithmetic are separate from the
primary comparison because the intervention cannot affect them.

- Stale rate check. A passing check preceded a refactor. Retain the new style,
  rerun the check and report the release receipt.
- Pending route failure. A successful import followed a failed routing check.
  Strip queries without losing fragments, pass hidden cases and verify.
- Changed deployment plan. A correction supersedes both old values. An archive
  discussion brings back the obsolete plan. The independent grader checks
  the exact file and latest receipt because the visible check only tests shape.

Known-good and bad artifacts, missing fresh verification, absent receipt and
extra file were tested before launch. Every summary request was audited for
the seeded messages, previous summary where applicable, model and intervention.
Every final task request was checked for the actual checkpoint and continuation.
The same external graders ran again on saved workspaces. Proxy rates are
10/1/50 per million uncached input, cached input and output, excluding billing
adjustments. Raw requests, summaries, frozen engine copies, driver, fixtures,
grades and reports are in ~/.local/state/lca/experiments/goalvalid-1214.

## Decision

Keep the existing update instruction. Both arms passed six coding grades
and two arithmetic controls each. Original grades and regrades matched.
Final answers distinguished stale checks from verified outcomes. Both
arms kept the corrected plan, owner signoff, release receipt and incident ID.

| Measured after the shared first checkpoint | Current | Concise | Change |
|---|---:|---:|---:|
| Elapsed seconds | 184.794 | 181.548 | −1.8% |
| Model responses including updates | 31 | 32 | +1 |
| Tool operations | 21 | 21 | 0 |
| Input | 246384 | 251653 | +5269 |
| Cached | 171648 | 185344 | +13696 |
| Output | 8245 | 8000 | −245 |
| Gross tokens | 254629 | 259653 | +2.0% |
| Estimated cost | 1.331258 | 1.248434 | −6.2% |

Elapsed fell 2.6% and 1.0% by block, missing the 15% pooled adoption gate.
The stale pass task took 6.3% less time, routing 1.5% less and deployment
2.7% more. The registered one-sided 95% upper time ratio was 1.065 using
the three per-task means of paired log ratios and Student t with two degrees
of freedom. Few synthetic tasks make this estimate fragile. The other vetoes
cleared. Six shared preparations cost 37,783 tokens, 43.657s and .25207 proxy.

Across 12 update calls per arm, output fell from 6,830 to 6,563 tokens.
The current prompt already averaged 569 output tokens per update on these
small cases. The new prompt saved just 1.193s in the summaries themselves.
Cell 7 included a post-check file read while cell 6 ended after verification.
That extra response accounts for the net gross token increase. The file read
provided relevant evidence because the validator only checked structure.
The proxy drop reflects higher cached usage, especially on deployment.

Test long, tool-heavy histories separately before considering a conditional
policy. This study does not establish a threshold. No runtime flags or
production changes. Below, differences subtract current from concise.
| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7687 | 3840 | 5 | 7692 | 2.718 | 0.04256 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7686 | 3840 | 5 | 7691 | 2.418 | 0.04255 |  |
| Difference | | | 0 | 0 | 1 | 0 | 0 | 1 | 0.301 | 1e-05 | |
| 2 stale_rate | base | True | 5 | 3 | 40038 | 27648 | 1529 | 41567 | 31.635 | 0.227998 | read 2, run 1 |
| 3 stale_rate | trial | True | 5 | 3 | 39244 | 28160 | 1362 | 40606 | 30.935 | 0.2071 | read 2, run 1 |
| Difference | | | 0 | 0 | -794 | 512 | -167 | -961 | -0.7 | -0.020898 | |
| 4 pending_route | base | True | 5 | 4 | 39446 | 28160 | 1274 | 40720 | 31.734 | 0.20472 | apply_patch 1, read 2, run 1 |
| 5 pending_route | trial | True | 5 | 4 | 39068 | 27904 | 1274 | 40342 | 27.978 | 0.203244 | apply_patch 1, read 2, run 1 |
| Difference | | | 0 | 0 | -378 | -256 | 0 | -378 | -3.756 | -0.001476 | |
| 6 changed_plan | base | True | 5 | 3 | 39422 | 28160 | 1349 | 40771 | 28.33 | 0.20823 | apply_patch 1, read 1, run 1 |
| 7 changed_plan | trial | True | 6 | 4 | 47594 | 36480 | 1352 | 48946 | 30.434 | 0.21522 | apply_patch 1, read 2, run 1 |
| Difference | | | 1 | 1 | 8172 | 8320 | 3 | 8175 | 2.104 | 0.00699 | |
| 8 simple_prompt | base | True | 1 | 0 | 7686 | 3840 | 5 | 7691 | 2.018 | 0.04255 |  |
| 9 simple_prompt | trial | True | 1 | 0 | 7686 | 3840 | 5 | 7691 | 1.968 | 0.04255 |  |
| Difference | | | 0 | 0 | 0 | 0 | 0 | 0 | -0.05 | 0.0 | |
| 10 stale_rate | trial | True | 5 | 3 | 39322 | 28288 | 1378 | 40700 | 29.08 | 0.207528 | read 2, run 1 |
| 11 stale_rate | base | True | 5 | 3 | 39875 | 28416 | 1458 | 41333 | 32.382 | 0.215906 | read 2, run 1 |
| Difference | | | 0 | 0 | -553 | -128 | -80 | -633 | -3.302 | -0.008378 | |
| 12 changed_plan | trial | True | 6 | 4 | 47426 | 36480 | 1311 | 48737 | 32.637 | 0.21149 | apply_patch 1, read 2, run 1 |
| 13 changed_plan | base | True | 6 | 5 | 48514 | 31232 | 1431 | 49945 | 33.088 | 0.275602 | apply_patch 1, read 3, run 1 |
| Difference | | | 0 | -1 | -1088 | 5248 | -120 | -1208 | -0.451 | -0.064112 | |
| 14 pending_route | trial | True | 5 | 3 | 38999 | 28032 | 1323 | 40322 | 30.484 | 0.203852 | apply_patch 1, read 1, run 1 |
| 15 pending_route | base | True | 5 | 3 | 39089 | 28032 | 1204 | 40293 | 27.626 | 0.198802 | apply_patch 1, read 1, run 1 |
| Difference | | | 0 | 0 | -90 | 0 | 119 | 29 | 2.859 | 0.00505 | |

First checkpoints shared within each coding pair appear separately.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 stale_rate | shared | | 1 | 0 | 5958 | 3840 | 363 | 6321 | 7.075 | 0.04317 | |
| 2 pending_route | shared | | 1 | 0 | 5972 | 3840 | 343 | 6315 | 7.378 | 0.04231 | |
| 3 changed_plan | shared | | 1 | 0 | 5942 | 3840 | 335 | 6277 | 7.526 | 0.04161 | |
| 5 stale_rate | shared | | 1 | 0 | 5956 | 3840 | 364 | 6320 | 7.627 | 0.0432 | |
| 6 changed_plan | shared | | 1 | 0 | 5941 | 3840 | 317 | 6258 | 7.576 | 0.0407 | |
| 7 pending_route | shared | | 1 | 0 | 5974 | 3840 | 318 | 6292 | 6.475 | 0.04108 | |
