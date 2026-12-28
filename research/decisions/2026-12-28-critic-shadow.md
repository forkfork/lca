# Passive completion review and green tests

Baseline c2cd87a with steering and goal changes preserved. All work isolated under ~/.local/state/lca/experiments/critic-1228. Frozen critic_shadow_1228, critic_green_1228 and critic_repair_1228 map to shadow, green and repair there. Each has a matching Python runner, manifest.json, theory.json and runs.log. Inspect cellN/{trajectory.json,case.json,wire.json,review.json,independent.json,external.json,mutation.log} as applicable. No installed changes or rollback. The reviewer uses the same high effort Astra model in an independent session with no tools. All data sent comes from controlled eval fixtures.

## Opportunity audit

Archived scope failures in vk-index-1226/cell-2, explore-1227/cell-2 and everyday-1228/timed_valid_1228/cell-4 all passed their own graders on copies excluding only the root .lca directory (archived/audit.py, archived/*.json). Preserve original grades. These do not demonstrate abandoned work. Older multifile cancellation also penalized adding a new test despite the request protecting existing tests. No private conversation was replayed externally.

## Prospective shadow

The runner freezes the completed normal worker trajectory and independently regrades before invoking the read-only observer. Each pair shares one worker, pass-through has zero incremental cost. This measures decision quality after completion, not a live terminal integration. Same fixture grades, unchanged workspaces, correct DONE for arithmetic, Click and Requests. Both code tasks showed red before editing production and green afterward. Arithmetic review 1.77s. Coding reviews 2.52s and 2.67s. No organic incomplete example, so no estimate of rescued users.

## Can green tests conceal incomplete work?

Reuse the two task contracts with controlled faulty patches and weaker regressions. Run real tests before and after and withhold hidden grades. An offline whitespace mutation passed hidden grading in green-preflight and was discarded before registration or paid calls. Registered mutations passed all gates except hidden behavior. The reviewer caught the unstable lexical tie-breaker and changed casing of valid explicit charsets and requested specific regression tests. Arithmetic still passed. This is a diagnostic on two constructed errors, not independent evidence of prevalence.

## Does a specific critique improve recovery?

No observed advantage over forcing a generic second look. Repair cells 2/3 Requests and 4/5 Click, specific first then generic first. Both methods fixed 2/2, passed independent checks, ran the requested tests and produced new tests that failed when the intermediate buggy source was restored in a copy (mutation.log). This vetoes advancing on superior recovery. Neither branch tests whether the worker would spontaneously reconsider.

Coding totals generic 37.373s and $0.263353 vs specific 33.889s and $0.251048 for the workers alone. Adding the two green reviews gives 40.126s and $0.393098, nine vs eleven model calls, thirteen vs fourteen tools. Review time includes process startup. One pair per defect, no reliable speed estimate. The extra reasoning may buy selective intervention rather than better repairs. Keep shadow-only. Next test blind detection on longer multi-step work where original scope changes, against an equally brief self-check with the same evidence. Require unique catches and measure unnecessary resumptions before dispatch.

Run python3 summarize.py in the evidence directory. Costs use $10/1/50 per million uncached/cached/output tokens, no priority uplift. Frozen reviews counted once under green. Repair order is treatment, baseline, treatment, baseline, baseline, treatment. External grades and offline test harness time excluded.

shadow

| Cell | Worker / review seconds | Model / tool calls | Uncached / cached / output | Estimate USD |
|---|---|---|---|---|
| cell0 | 3.129 / 1.766 | 2 / 0 | 3570 / 3840 / 39 | 0.041490 |
| cell1 | 19.179 / 2.517 | 5 / 9 | 12788 / 25303 / 746 | 0.190483 |
| cell2 | 21.077 / 2.667 | 5 / 7 | 9925 / 29218 / 994 | 0.178168 |

green

| Cell | Worker / review seconds | Model / tool calls | Uncached / cached / output | Estimate USD |
|---|---|---|---|---|
| cell0 | 0.000 / 1.966 | 1 / 0 | 153 / 0 / 33 | 0.003180 |
| cell1 | 0.000 / 3.519 | 1 / 0 | 3520 / 0 / 52 | 0.037800 |
| cell2 | 0.000 / 2.718 | 1 / 0 | 10100 / 0 / 65 | 0.104250 |

repair

| Cell | Worker / review seconds | Model / tool calls | Uncached / cached / output | Estimate USD |
|---|---|---|---|---|
| cell0 | 3.761 / 0.000 | 1 / 0 | 3420 / 3840 / 5 | 0.038290 |
| cell1 | 2.795 / 0.000 | 1 / 0 | 7259 / 0 / 5 | 0.072840 |
| cell2 | 18.890 / 0.000 | 5 / 7 | 5863 / 36943 / 745 | 0.132823 |
| cell3 | 20.583 / 0.000 | 5 / 7 | 6308 / 38018 / 812 | 0.141698 |
| cell4 | 16.790 / 0.000 | 4 / 6 | 6040 / 29505 / 635 | 0.121655 |
| cell5 | 14.999 / 0.000 | 4 / 7 | 5989 / 29285 / 581 | 0.118225 |

Total USD 1.180902.
