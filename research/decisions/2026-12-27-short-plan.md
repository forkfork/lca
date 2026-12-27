# Short visible checklist steps

The [exploration audit](2026-12-27-exploration-rounds.md) found 33 standalone planning calls. On local trace 770364 call 10:4 a single plan took 12.88 s. This screen adds one sentence to the update_plan description asking for two or three concrete action phrases of at most eight words each, including verification. Both coding prompts explicitly ask for a checklist after inspection and before implementation. This tests checklist cost conditional on planning. It does not measure natural plan frequency.

## Infrastructure and discarded attempts

The [first screen](../../evals/theories/frozen/short_plan_1227.json) stopped after checkout baseline. Public and hidden tests, edits and verification passed. Scope failed solely on the empty job index and lock left by LCA. The isolated [second registration](../../evals/theories/frozen/short_plan_v2_1227.json) applied path_prepend-style metadata exemptions to both graders. Known good, broken, extra-file and malformed state controls were checked. All three first-screen workspaces passed independent regrading with the corrected graders. The second screen then stopped on a changed verification_evidence Python bytecode cache after grading checkout. The [third registration](../../evals/theories/frozen/short_plan_v3_1227.json) disables grader bytecode writes. No runtime or prompt changes between registrations. Preserve all attempts separately.

Discarded runs below. Tokens are input / cached / uncached / output. Costs use proxy USD 10/1/50 per million uncached/cached/output excluding priority and grading.

| Run | Seconds | Calls | Tools | Tokens | Proxy |
|---|---:|---:|---:|---|---:|
| v1 arithmetic base | 2.684 | 1 | 0 | 7253/3840/3413/5 | .038220 |
| v1 arithmetic short | 3.560 | 1 | 0 | 7271/3840/3431/5 | .038400 |
| v1 checkout base | 25.095 | 5 | 9 | 45300/38583/6717/1082 | .159853 |
| v2 arithmetic base | 3.004 | 1 | 0 | 7252/3840/3412/5 | .038210 |
| v2 arithmetic short | 2.873 | 1 | 0 | 7269/3840/3429/5 | .038380 |
| v2 checkout base | 23.499 | 5 | 10 | 46319/39079/7240/1099 | .166429 |

Each discarded checkout run had three patches, two finds, a grep, one plan and one run with one read in v1 and two in v2. Combined excluded proxy $0.479492.

## Completed comparison — drop the wording change

All six fresh cells passed original grades, regrades, protocol checks and requested verification. Each coding session showed a standalone checklist with concrete actions and verification. All candidate steps met the word limit. Both arms preserved scope, covered requirements and gave supported final reports. The 187-test preflight passed. Use priority Astra high throughout.

Baseline → short, with the same token convention as above.

| Task | Seconds (delta) | Calls | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 2.431 → 2.330 (−0.101) | 1 → 1 | 0 → 0 | 7253/3840/3413/5 → 7268/3840/3428/5 | .038220 → .038370 (+.000150) |
| Checkout | 25.987 → 29.551 (+3.564) | 5 → 6 | 9 → 12 | 45569/38702/6867/1166 → 56966/49556/7410/1122 | .165672 → .179756 (+.014084) |
| Policy | 17.067 → 19.938 (+2.871) | 5 → 5 | 8 → 8 | 41768/36296/5472/584 → 42251/36655/5596/517 | .120216 → .118465 (−.001751) |

Both coding arms per task used two finds, one grep, one plan and one run. Checkout used three patches and one versus four reads. Policy used one patch and two reads each. Total v3 proxy $0.660699. All attempts combined $1.140191.

Checklist text shrank 293 → 119 bytes on checkout and 273 → 136 on policy (54.95% pooled reduction). Plan request output fell 155 → 59 and 117 → 62 tokens. Plan provider time fell 4.151 → 2.649 s and 2.984 → 2.726 s (24.67% pooled). Both plans retained the important actions, although the shorter ones gave less detail about edge cases.

Coding elapsed increased 43.054 → 49.489 s (+14.95%), calls increased 10 → 11 and proxy rose $0.285888 → $0.298221 (+4.31%). The plan-size and cost gates passed. Time, calls and the per-task time cap on policy failed. In cell 3 request 2 the agent read three extra files before planning. Even with identical call counts on policy, inspection and patch requests were slower. One pair each cannot attribute those differences to wording. Do not adopt or claim a general slowdown.

Evidence under `~/.local/state/lca/experiments/` in explore-1227, short-plan-v2-1227 and short-plan-v3-1227 includes frozen trees, mock requests, manifests, transcripts, original grades and regrades. Infrastructure repairs stayed in those experiment copies. No installed code changes.
