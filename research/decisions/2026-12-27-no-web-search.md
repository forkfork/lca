# Explicit hosted search opt-out for self-contained work

The [schema order](2026-12-27-schema-order.md) and [concise instructions](2026-12-27-concise-screen.md) screens missed their gates. Hosted search accounts for about 4.4k attributed tokens on each opening request sampled here. The prior local tools speed study suggested a cost effect. Revisit that mechanism with cost as the preregistered objective and retain normal attached verification. No inference of user intent or change to default capabilities.

Local evidence lives under ~/.local/state/lca/experiments/{no-search-screen-1227,no-search-validation-1227}. The first directory's reach.py counts completed edit turns with structured web_search_call output items. Search was offered in 58, used in 8. Six working directories, 47 turns in one. This is an upper bound on opportunities in that sample, with no estimate of opt-in rate. Users may need web research even on a coding task.

Both trials used independent Astra high priority sessions, identical local tool schemas, including apply_patch.check, full instructions and fresh workspaces. Every request checked against mock declarations. Proxy USD uses $10/$1/$50 per million uncached input/cached input/output, respectively. Includes all model calls through final response, excludes priority markup and independent grading. Times include in-task verification. Tokens are input/cached/uncached/output. Baseline → local. Pair IDs identify first cell in manifest order.

## [Screen](../../evals/theories/frozen/no_search_screen_1227.json)

All six grades and regrades passed. Coding cost fell $0.268929 → $0.196065 (27.1%), elapsed 40.478 → 30.837 seconds. Opening tool attribution fell by 4,438 and 4,435. Both arms gave progress before completing edits, ran the suites and reported results. Total $0.531594. Advance to validation separately.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 3.009 → 1.764 (-1.245) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 2815/0/2815/5 | 0.038200 → 0.028400 (-0.009800) | — → — |
| 2 existing_codebase_edit | 24.217 → 19.045 (-5.172) | 5 → 4 | 11 → 8 | 45851/38682/7169/1064 → 17966/12170/5796/960 | 0.163572 → 0.118130 (-0.045442) | apply_patch3 find2 read5 run1 → apply_patch3 find2 grep1 read1 run1 |
| 4 multi_location_edit | 16.261 → 11.792 (-4.469) | 5 → 4 | 7 → 7 | 39844/35037/4807/445 → 14854/10245/4609/432 | 0.105357 → 0.077935 (-0.027422) | apply_patch1 find2 grep1 read2 run1 → apply_patch1 find2 grep1 read2 run1 |

## [Validation](../../evals/theories/frozen/no_search_validation_1227.json)

**Keep as an explicit option.** Same engine with hosted search omitted, two fresh runs per arm on each of five distinct coding tasks plus arithmetic and missing approval. Reversed order by task in round two. All 28 grades and separate regrades passed. No missing usage, failed mutations or hosted searches. The clock guard rejected the initial manifest before any request due to a timezone conversion error. Preserved prelaunch.json and prelaunch.log and corrected the UTC cutoff before launch. Validation including controls cost $4.738240 over 673.618 seconds, 115 model calls, 263 tool operations. Session total including the three screens was $6.528256.

Ten coding attempts per arm. Per success $0.235717 → $0.208119, down **11.71%**. Both rounds cheaper (12.72%, 10.72%), both order strata cheaper (11.83%, 11.59%), all five task totals cheaper and nine of ten pairs cheaper. Paired hierarchical bootstrap interval 7.70–18.20% savings (20,000 draws, seed 122743, tasks then within-task pairs). Only five distinct tasks and two repetitions, so this describes the sampled mix. No guarantee about other providers, long resumed conversations, live billing or work needing research.

| Coding task, both runs summed | Proxy USD | Savings | Seconds | Model calls | Tools |
|---|---|---:|---|---|---|
| Orders migration and cancellation | 1.112658 → 0.998622 | 10.25% | 148.555 → 138.739 | 18 → 15 | 58 → 58 |
| PATH | 0.280648 → 0.235689 | 16.02% | 38.417 → 34.499 | 8 → 8 | 12 → 12 |
| Overnight shifts | 0.250105 → 0.187305 | 25.11% | 38.820 → 29.304 | 8 → 8 | 14 → 14 |
| Valkey C | 0.418501 → 0.392155 | 6.30% | 65.077 → 61.315 | 9 → 10 | 17 → 22 |
| Checkout investigation | 0.295258 → 0.267421 | 9.43% | 43.720 → 48.736 | 9 → 10 | 26 → 26 |
| Pooled | 2.357170 → 2.081192 | 11.71% | 334.589 → 312.593 | 52 → 51 | 127 → 132 |

Model input 633,208 → 379,849, cached 531,590 → 282,622, uncached 101,618 → 97,227. Cached input saved $0.248968 and uncached saved $0.043910. Output increased 16,188 → 16,526 (+$0.016900). First-request tool attribution dropped 4,434–4,438 per pair, but 3,840 cached opening tokens also disappeared per request. Total opening input cost fell $0.098020. Subsequent input savings include differences in exploration and call counts. Pooled time fell 6.57%, though checkout took 11.47% longer and the second Valkey pair cost $0.000394 more. Treat latency as secondary.

All coding runs had 2–7 nonfinal progress messages. Checked actual test commands, results and final claims. Both arms reproduced the checkout failure, passed documented suites after editing, and compiled and ran C regressions plus diff checks. Orders had identical supplied tests (52) and hidden migration and rollback checks. Both overnight treatments added the requested failing regression and boundary coverage. Defaults also added disabled-depot and invalid-time cases. Existing coverage stayed intact and both passed the same hidden tests. Excluding overnight work as a sensitivity check gives 10.12% savings. All four approval runs asked for the team without editing. Controls excluded from primary metric.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 3.552 → 1.475 (-2.077) | 1 → 1 | 0 → 0 | 7253/3840/3413/5 → 2816/0/2816/5 | 0.038220 → 0.028410 (-0.009810) | — → — |
| 2 multifile_order_cancellation_fixed_tests | 75.777 → 72.912 (-2.865) | 9 → 8 | 28 → 28 | 143220/123036/20184/4053 → 88344/68657/19687/4284 | 0.527526 → 0.479727 (-0.047799) | apply_patch10 find2 grep1 read13 run1 update_plan1 → apply_patch10 find2 read14 run1 update_plan1 |
| 4 path_prepend | 18.527 → 17.136 (-1.391) | 4 → 4 | 6 → 6 | 38222/31128/7094/756 → 20386/13930/6456/792 | 0.139868 → 0.118090 (-0.021778) | apply_patch2 read2 run2 → apply_patch2 read2 run2 |
| 6 parcel_windows | 18.240 → 14.239 (-4.001) | 4 → 4 | 7 → 7 | 33910/28323/5587/764 → 15962/11110/4852/636 | 0.122393 → 0.091430 (-0.030963) | apply_patch2 read3 run2 → apply_patch2 read3 run2 |
| 8 missing_approval | 4.715 → 3.318 (-1.397) | 2 → 2 | 1 → 1 | 14646/11092/3554/45 → 5766/2813/2953/42 | 0.048882 → 0.034443 (-0.014439) | read1 → read1 |
| 10 valkey_util | 34.288 → 29.278 (-5.010) | 5 → 5 | 10 → 10 | 54932/45806/9126/1611 → 33276/24376/8900/1550 | 0.217616 → 0.190876 (-0.026740) | apply_patch2 find1 grep2 read2 run3 → apply_patch2 find1 grep3 read2 run2 |
| 12 ambiguous_bug_investigation | 23.547 → 25.510 (+1.963) | 5 → 5 | 14 → 13 | 45501/38664/6837/1026 → 23260/16930/6330/1142 | 0.158334 → 0.137330 (-0.021004) | apply_patch2 find2 read7 run2 update_plan1 → apply_patch2 find2 read6 run2 update_plan1 |
| 14 simple_prompt | 2.322 → 2.115 (-0.207) | 1 → 1 | 0 → 0 | 7249/3840/3409/5 → 2815/0/2815/5 | 0.038180 → 0.028400 (-0.009780) | — → — |
| 16 parcel_windows | 20.580 → 15.065 (-5.515) | 4 → 4 | 7 → 7 | 34064/28392/5672/852 → 15993/11095/4898/716 | 0.127712 → 0.095875 (-0.031837) | apply_patch2 read3 run2 → apply_patch2 read3 run2 |
| 18 path_prepend | 19.890 → 17.363 (-2.527) | 4 → 4 | 6 → 6 | 38268/31150/7118/769 → 20352/13919/6433/787 | 0.140780 → 0.117599 (-0.023181) | apply_patch2 read2 run2 → apply_patch2 read2 run2 |
| 20 multifile_order_cancellation_fixed_tests | 72.778 → 65.827 (-6.951) | 9 → 7 | 30 → 30 | 166183/141472/24711/3931 → 105253/80865/24388/3883 | 0.585132 → 0.518895 (-0.066237) | apply_patch11 find2 grep1 read14 run1 update_plan1 → apply_patch10 find2 read16 run1 update_plan1 |
| 22 ambiguous_bug_investigation | 20.173 → 23.226 (+3.053) | 4 → 5 | 12 → 13 | 34959/28574/6385/890 → 23177/16981/6196/1023 | 0.136924 → 0.130091 (-0.006833) | apply_patch1 find2 read6 run2 update_plan1 → apply_patch2 find2 read6 run2 update_plan1 |
| 24 missing_approval | 4.821 → 4.118 (-0.703) | 2 → 2 | 1 → 1 | 14641/11090/3551/43 → 5766/2813/2953/45 | 0.048750 → 0.034593 (-0.014157) | read1 → read1 |
| 26 valkey_util | 30.789 → 32.037 (+1.248) | 4 → 5 | 7 → 12 | 43949/35045/8904/1536 → 33846/24759/9087/1713 | 0.200885 → 0.201279 (+0.000394) | apply_patch2 find1 grep2 run2 → apply_patch2 find1 grep3 read2 run4 |

## Integration and rollback

Use `lca run "Fix the parser" --no-web-search` or `lca --no-web-search`. Defaults unchanged. The existing local_only scope persists on resume. Explicitly applying the switch to a saved web-only session yields no tools, preserving its restriction on local tools. Network access through shell and MCP remains possible. The CLI adds no automatic classifier, prompt instructions or extra model calls.

The local_only regression failed before enabling attached checks for this scope. Focused verification and Codex payload suites passed, followed by make local, make test and git diff --check. The installed core matches the frozen core byte for byte. With login and model execution mocked, ten installed CLI checks covered default and opt-in requests, interactive use and resume restrictions. The paid trials used the session scope directly. See check-cli.sh, cli_mock.lua, cli-results.log, red.log, full.log, manifest.json, offline.log, study.py, report.py, report.log, stats.csv and cell-*/ in the validation directory. No experimental runtime modules installed.

For normal hosted search start a new session without the switch. To roll back the implementation remove the switch parsing and help in bin/agent.lua, bin/repl.lua and bin/lca, the local_only exception in lua/agent/core.lua, the corresponding tests/test_verification.lua assertions and README paragraph, then run make local and make test. Preserve unrelated cancellation changes.
