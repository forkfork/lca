# Displaying a checklist before the first edit in one model response

The [short-plan study](2026-12-27-short-plan.md) showed standalone planning on all four coding runs, including short-plan-v3-1227/cell-2 calls 1:2–3. Two separate screens kept the same tasks and requested a checklist before implementation without naming a particular tool. Priority Astra high, seeded task order with opposite coding arm orders. No pooling. A checklist counts only if its successful tool result precedes the first edit start. This checks event order, not UI rendering. Documented tests must succeed after the last mutation. All costs below are token proxies at $10/1/50 per million uncached/cached/output, excluding priority and grading.

## Explicit tool instruction — drop

[Registration](../../evals/theories/frozen/plan_pair_1227.json). The update_plan description asked for the plan and first independent patches in the same response, with the plan first. Mock execution confirmed ordering. All six cells passed grading, independent regrading and protocol checks. All four coding plans covered implementation and verification, but none shared a request with an edit. Coding time increased 47.162 → 50.164 s. Calls fell 11 → 10 because checkout inspection changed. The intended mechanism did not activate, so the cost drop $0.357398 → $0.296924 cannot be attributed to batching.

Baseline → treatment. Tokens show input / cached / uncached / output.

| Task | Seconds (delta) | Calls | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 2.636 → 2.862 (+0.226) | 1 → 1 | 0 → 0 | 7250/3840/3410/5 → 7290/3840/3450/5 | .038190 → .038590 (+.000400) |
| Policy | 16.865 → 18.196 (+1.331) | 5 → 5 | 8 → 8 | 42455/32890/9565/654 → 42639/36892/5747/619 | .161240 → .125312 (−.035928) |
| Checkout | 30.297 → 31.968 (+1.671) | 6 → 5 | 12 → 10 | 57830/50088/7742/1373 → 47716/40372/7344/1156 | .196158 → .171612 (−.024546) |

All coding runs used two finds, a plan and a run. Policy used one patch, two reads and a grep each. Checkout used three patches, four → one reads and one → two greps. Step bytes were 254 → 301 and 287 → 326 respectively. Total proxy $0.731102.

## Attached checklist — advance to fresh validation only

[Registration](../../evals/theories/frozen/plan_patch_1227.json). The isolated prototype adds an optional plan array to apply_patch. It runs the normal checklist tool before the first patch, retaining the separate tool option. Mock tests confirmed order and that an invalid status prevented the edit. All six live cells passed grading, independent regrading and protocol checks. All four coding checklists named the work and verification, and all final reports reflected successful checks.

| Task | Seconds (delta) | Calls | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 2.718 → 3.119 (+0.401) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7308/3840/3468/5 | .038200 → .038770 (+.000570) |
| Policy | 20.263 → 16.680 (−3.583) | 5 → 4 | 9 → 8 | 42788/36886/5902/794 → 33473/27816/5657/648 | .135606 → .116786 (−.018820) |
| Checkout | 27.414 → 24.431 (−2.983) | 5 → 4 | 10 → 9 | 46477/39162/7315/1191 → 36292/29670/6622/1117 | .171862 → .151740 (−.020122) |

Both treatments used the attached plan. Policy control combined planning with a read, checkout control planned alone. All coding runs used two finds, a grep, a plan and a run. Policy used one patch and three → two reads. Checkout used three patches and two → one reads. Step bytes were 210 → 262 and 246 → 349. Coding elapsed fell 47.677 → 41.111 s (13.77%), calls 10 → 8, proxy $0.307468 → $0.268526 (12.67%). All gates passed. Total proxy $0.652964.

One pair per task, explicit checklist requests and fewer reads limit generalization. The prototype adds dispatch, tool-budget and cancellation handling. A plan event comes before mutation but the model has already generated the edit, which can delay initial visibility. Next validate with repeated fresh tasks including natural plan choice, measure time to the first visible plan, and test cancellation, restricted tool scopes, duplicate or late plans, empty checklists and failed patch recovery. No installed changes.

Evidence under `~/.local/state/lca/experiments/plan-pair-1227/` and `~/.local/state/lca/experiments/plan-patch-1227/` includes frozen trees, manifests, mock checks, grader controls, provider bodies, transcripts and grades. Preflight passed 187 tests.
