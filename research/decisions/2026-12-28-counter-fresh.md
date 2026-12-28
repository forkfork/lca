# Counterexample checks on unseen completions

Starting c2cd87a with pending local work intact. No installed changes. The previous probe/2local found invalid clock input after passing tests, while guards/2local exceeded the clean-control overhead gate. Can explicit counterexample search beat a neutral second look elsewhere?

Local evidence under ~/.local/state/lca/experiments/critic-1228. Frozen counter_fresh_1228, counter_receipt_1228 and counter_scope_1228 map to counter, receipt and focused. Each includes trial.py, manifest.json, replay.json, mock.log, grade.log, runs.log, branch directories containing provider requests, responses, trajectory.json, workspace, grade.json, mutation.log and metrics.json. See counter/fixtures.py for new seeds and grader controls, receipt/change.py and focused/change.py for variants. compare.py prints stage totals. No private traces replayed. Only isolated harness and fixture copies changed. Baseline engine Lua matched checkout.

## Design and outcomes

Use scripted green handoffs with real passing tests. No hidden probes, reference fixes or indication of which tasks are broken in worker messages. Astra high priority and unchanged tools. Compare a neutral reconsideration to the original probe notice. Reverse order in round two. Arithmetic is fresh and unchanged in both arms. Only follow-up cost and elapsed time counted. Check actual file changes, public and hidden tests, post-edit verification and whether added tests fail with the seeded code. Scripted completions with source in view test detection conditional on a review, not frequency or whether review should trigger.

Both prompts corrected all four broken replays, including descending ID tie handling when paging a busy feed and literal percent bytes in Lua replacement text. Every repair passed independent checks and added a test catching the original. Neutral took 77.41s and $0.533843 vs counterexample 82.57s and $0.500776 over these four. Both 16 calls, 20 vs 24 tools. No extra protected fixes, so reject the broad notice. The registration also vetoed editing correct controls. Invoice rounding and path splitting had independent integer and byte-level probes.

Receipt-only diagnostic. Keep the same fixtures but omit source from both prompts, leaving files on disk. Both recovered both tasks again. Neutral 36.48s and $0.220631 vs 48.69s and $0.322497. The samples overlap the main study and cannot be treated as fresh validation. No unique recovery.

## Narrower instruction

Require a demonstrated unmet requirement and leave optimization alone unless explicitly requested. Compare to the broad notice on the prior intake and splitter cases. Both fixed the intake issue and verified the result. The initial automated mutation check mistakenly restored a pre-overnight slots.py without in_window, causing an import error. Retained both original logs. Regraded both arms on copies of the actual seed with just the new tests, using focused/regrade.py. Both now fail for missing ValueError as intended (mutation-regrade.log). focused/edge.log verifies actual signed and space-padded rejection, valid overnight acceptance and ordinary rejection. No trial or gate was replaced.

In both orders the broad notice rewrote a correct Lua splitter, where neutral did not. Across four intact replays neutral used 37.81s, 12 tools and $0.302469. Broad used 72.71s, 18 tools and $0.462281. It found a genuine allocation saving outside the requested change, but failed both tool and time bounds on the splitter. Neither edited the clean invoice.

In the scoped screen the broad arm again rewrote the splitter in 28.65s with seven tools. The focused arm left it intact in 8.13s with three tools. Intake took 21.24s and 23.50s respectively with four tools each. This passes the narrower diagnostic gate on two reused cases only. Keep runtime unchanged. The narrower check is the candidate to compare directly against neutral on future unrelated ambiguous handoffs. There is no evidence yet that it beats neutral on fresh work. The visible-code tasks have only two independent bugs and two clean implementations. Randomization does not remove backend noise, and overlapping campaigns can affect latency. No inference of everyday prevalence or time saved.

## Metrics

All 32 launches including arithmetic. USD proxy 10/1/50 per million uncached/cached/output, excluding priority uplift. Total $3.294011. Includes driver startup through final answer. Offline checks excluded. Arrows are neutral to broad except focused, which is broad to scoped. See verified.log for command checks.

### counter

| Round / task | Elapsed s | Calls | Tools | Uncached | Cached | Output | USD |
|---|---|---|---|---|---|---|---|
| 1 simple_prompt | 5.47 → 2.57 | 1 → 1 | 0 → 0 | 3430 → 3429 | 3840 → 3840 | 5 → 5 | 0.03839 → 0.03838 |
| 1 literal_replace | 15.89 → 17.59 | 4 → 4 | 5 → 6 | 8531 → 4984 | 23573 → 27794 | 709 → 721 | 0.144333 → 0.113684 |
| 1 feed_page | 20.84 → 22.0 | 4 → 4 | 5 → 6 | 5075 → 5585 | 27668 → 28351 | 896 → 1085 | 0.123218 → 0.138451 |
| 1 price_total | 11.03 → 9.18 | 3 → 2 | 3 → 3 | 4512 → 4324 | 19164 → 11421 | 393 → 290 | 0.083934 → 0.069161 |
| 1 path_parts | 7.73 → 26.8 | 3 → 5 | 3 → 6 | 4072 → 6057 | 19107 → 37177 | 137 → 1319 | 0.066677 → 0.163697 |
| 2 simple_prompt | 2.67 → 2.57 | 1 → 1 | 0 → 0 | 3429 → 3428 | 3840 → 3840 | 5 → 5 | 0.03838 → 0.03837 |
| 2 literal_replace | 17.79 → 19.14 | 4 → 4 | 5 → 6 | 8514 → 5140 | 23555 → 28006 | 700 → 776 | 0.143695 → 0.118206 |
| 2 feed_page | 22.9 → 23.85 | 4 → 4 | 5 → 6 | 5084 → 5381 | 27657 → 28275 | 882 → 967 | 0.122597 → 0.130435 |
| 2 path_parts | 8.23 → 26.61 | 3 → 5 | 3 → 6 | 4157 → 6053 | 19115 → 36962 | 202 → 1274 | 0.070785 → 0.161192 |
| 2 price_total | 10.83 → 10.13 | 3 → 2 | 3 → 3 | 4456 → 4336 | 19163 → 11421 | 347 → 269 | 0.081073 → 0.068231 |

Cost 1.952889

### receipt

| Round / task | Elapsed s | Calls | Tools | Uncached | Cached | Output | USD |
|---|---|---|---|---|---|---|---|
| 1 simple_prompt | 2.82 → 2.42 | 1 → 1 | 0 → 0 | 3429 → 7268 | 3840 → 0 | 5 → 5 | 0.03838 → 0.07293 |
| 1 literal_replace | 17.59 → 21.84 | 4 → 5 | 5 → 6 | 4549 → 5229 | 27054 → 35576 | 687 → 953 | 0.106894 → 0.135516 |
| 1 feed_page | 18.89 → 26.85 | 4 → 5 | 5 → 6 | 4717 → 9477 | 27317 → 32361 | 785 → 1197 | 0.113737 → 0.186981 |

Cost 0.654438

### focused

| Round / task | Elapsed s | Calls | Tools | Uncached | Cached | Output | USD |
|---|---|---|---|---|---|---|---|
| 1 simple_prompt | 3.27 → 2.62 | 1 → 1 | 0 → 0 | 7267 → 3429 | 0 → 3840 | 5 → 5 | 0.07292 → 0.03838 |
| 1 open_intake | 21.24 → 23.5 | 4 → 4 | 4 → 4 | 8142 → 8657 | 36631 → 37199 | 857 → 1068 | 0.160901 → 0.177169 |
| 1 path_parts | 28.65 → 8.13 | 5 → 2 | 7 → 3 | 6183 → 4329 | 38108 → 11386 | 1378 → 276 | 0.168838 → 0.068476 |

Cost 0.686684
