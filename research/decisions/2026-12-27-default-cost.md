# Default cost trials, 27 December

Baseline is the working tree with patch cancellation and optional --no-web-search, using default hosted search. Evidence directories below are relative to ~/.local/state/lca/experiments. Each contains its own frozen tree, study.py, manifest, raw requests and responses, result, trajectory, workspace and independent regrade per cell. Model Astra high priority, independent sessions, costs in proxy USD per million uncached/cached/output $10/$1/$50 including model work through final reporting, excluding priority markup and external grading. Tokens input/cached/uncached/output. Arrows show default → candidate. Controls reported separately.

Historical returned editing turns from order-screen-1227/usage.py covered six directories, 58 tasks, 640 responses. One directory had 47 turns with $41.476 cached, $12.984 uncached and $11.034 output. Logs end December 17. The two largest logs are shell-heavy, unlike current fresh coding fixtures with native reads. Inspect deferred-1227/{survey,jobsurvey,timer}.py. Avoid assuming historical task frequencies generalize. Ranked opportunities were repeated waits on long jobs, repeated source labels on reads and hosted tool overhead conditional on search use. Eval preflight passed 187 tests.

## [Wait duration guidance](../../evals/theories/frozen/wait_guidance_1227.json)

Drop. Trace 770364 call 24:10 paid 125631 input for an explicit 30s poll with new metrics. 56 still-running 30s results concentrated in this log, so simply increasing the default would miss them. A revised description recommended longer waits when idle. Four grades and independent regrades passed, including replay before edit, hidden cases and verification. Only empty job metadata remained. The 75s synthetic delay was disclosed to the model. It chose 80s and 90s initial waits, so the targeted wait did not activate. No model call saved, coding proxy down 0.81%, time up 1.95%. Total $0.386412, deferred-1227. Unknown-duration jobs remain a different case.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 2.897 → 2.960 (+0.063) | 1 → 1 | 0 → 0 | 7250/0/7250/5 → 7262/3840/3422/5 | 0.072750 → 0.038310 (-0.034440) | — → — |
| 2 parcel_windows | 97.942 → 99.850 (+1.908) | 5 → 5 | 8 → 7 | 41823/36105/5718/899 → 41504/36047/5457/930 | 0.138235 → 0.137117 (-0.001118) | apply_patch2 read3 run3 → apply_patch2 read3 run2 |

## [Source ranges](../../evals/theories/frozen/raw_slices_1227.json)

Advance to [fresh validation](../../evals/theories/frozen/raw_validation_1227.json). Coding cost $0.263466 → $0.250492 (-4.92%), time 39.642 → 35.351s. All six grades and regrades passed, including regressions failing on original code then passing. Checked native model output against exact read results and first/last line numbers in every outgoing request. Numbered UI results intact. Both treatments activated but Click did less inspection, so attribute cautiously. Total $0.590368, raw-slices-1227.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 2.819 → 3.026 (+0.207) | 1 → 1 | 0 → 0 | 7250/3840/3410/5 → 7253/3840/3413/5 | 0.038190 → 0.038220 (+0.000030) | — → — |
| 2 path_prepend | 20.937 → 19.694 (-1.243) | 4 → 4 | 6 → 6 | 38219/31128/7091/754 → 37136/30416/6720/732 | 0.139738 → 0.134216 (-0.005522) | apply_patch2 read2 run2 → apply_patch2 read2 run2 |
| 4 click_options | 18.705 → 15.657 (-3.048) | 4 → 4 | 8 → 6 | 35236/29198/6038/683 → 34196/28576/5620/630 | 0.123728 → 0.116276 (-0.007452) | apply_patch2 grep2 read2 run2 → apply_patch2 grep1 read1 run2 |

## [On-demand web search](../../evals/theories/frozen/on_demand_1227.json)

Drop before paid launch. web-on-demand-1227/enable.py validated the tool switch with a fake provider and isolation under all, none, web_only and local_only. However deferred-1227/reach.py counted the first hosted search call by session in structured logs with edits. Six of seven sessions used search, three on the first response. Only 34/723 responses preceded activation or never needed it. Six extra round trips plus potential prefix invalidation make this a poor fit to observed use even if short local screens win. This corrects the overoptimistic turn-level reach estimate for session-sticky activation. No claims about paid latency or take-up. $0.

### Keep source ranges by default

raw-validation-1227, $4.837222 total including controls, 713.229 seconds, 110 model calls, 270 operations. All 28 grades and regrades passed, no failed mutations, 2–6 progress messages on each coding run, all four approval runs stopped and asked. Every coding treatment used reads. Compared each delivered slice with the numbered UI result, preserving range, source including indentation and cap diagnostics. All checks ran after final edits, including supplied Orders suite, C compile and diff check, and checkout reproduction before changes. No incorrect claims found.

Pooled coding $2.297627 → $2.191847 (-4.60%), time 344.872 → 336.793s (-2.34%), 50 → 48 model calls, 132 → 134 operations. Input 579834 → 540332, cached 478307 → 443547, uncached 101527 → 96785, output 16081 → 15609. Both rounds cheaper (5.13%, 4.06%) and both order strata cheaper (5.96%, 3.19%). Nine of ten pairs cheaper. Paired hierarchical bootstrap 95% intervals for savings 1.74–8.64% cost and -12.61–12.70% elapsed (report.py, 20000 draws, seed 122754). Time remains uncertain. Small sample. Native reads were less frequent in historical shell-heavy sessions. Numbered UI output stays intact but the model has to count within a slice to cite exact lines. No dedicated line-citation study.

| Task | Cost reduction | Time reduction |
|---|---:|---:|
| Orders | 3.76% | 4.90% |
| Valkey | 0.71% | -14.11% |
| Requests | 4.41% | -2.88% |
| Checkout | 12.38% | 18.27% |
| Overnight | 5.08% | 4.93% |

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 3.119 → 3.059 (-0.060) | 1 → 1 | 0 → 0 | 7253/3840/3413/5 → 7251/3840/3411/5 | 0.038220 → 0.038200 (-0.000020) | — → — |
| 2 valkey_util | 33.494 → 47.203 (+13.709) | 5 → 5 | 9 → 10 | 56069/46391/9678/1587 → 56116/46843/9273/1579 | 0.222521 → 0.218523 (-0.003998) | apply_patch2 find1 grep2 read2 run2 → apply_patch2 find1 grep3 read1 run3 |
| 4 ambiguous_bug_investigation | 29.263 → 24.092 (-5.171) | 5 → 4 | 12 → 12 | 44820/38181/6639/987 → 34578/28354/6224/943 | 0.153921 → 0.137744 (-0.016177) | apply_patch2 find2 read6 run2 → apply_patch1 find2 read6 run2 update_plan1 |
| 6 missing_approval | 4.438 → 4.969 (+0.531) | 2 → 2 | 1 → 1 | 14636/11088/3548/45 → 14639/11090/3549/39 | 0.048818 → 0.048530 (-0.000288) | read1 → read1 |
| 8 parcel_windows | 20.661 → 20.026 (-0.635) | 4 → 4 | 7 → 7 | 34157/28448/5709/790 → 33566/28101/5465/752 | 0.125038 → 0.120351 (-0.004687) | apply_patch2 read3 run2 → apply_patch2 read3 run2 |
| 10 multifile_order_cancellation_fixed_tests | 64.799 → 67.669 (+2.870) | 6 → 6 | 32 → 31 | 114604/90374/24230/3753 → 105334/83672/21662/3740 | 0.520324 → 0.487292 (-0.033032) | apply_patch10 find2 grep1 read17 run1 update_plan1 → apply_patch10 find2 grep1 read16 run1 update_plan1 |
| 12 requests_charset | 21.324 → 23.036 (+1.712) | 4 → 5 | 7 → 7 | 36054/29341/6713/934 → 42946/36863/6083/872 | 0.143171 → 0.141293 (-0.001878) | apply_patch2 grep1 read2 run2 → apply_patch2 grep1 read2 run2 |
| 14 simple_prompt | 3.122 → 2.686 (-0.436) | 1 → 1 | 0 → 0 | 7253/3840/3413/5 → 7254/3840/3414/5 | 0.038220 → 0.038230 (+0.000010) | — → — |
| 16 multifile_order_cancellation_fixed_tests | 72.271 → 62.682 (-9.589) | 8 → 6 | 27 → 31 | 121836/102545/19291/3684 → 101733/80507/21226/3646 | 0.479655 → 0.475067 (-0.004588) | apply_patch10 find2 read13 run1 update_plan1 → apply_patch10 find2 read17 run1 update_plan1 |
| 18 ambiguous_bug_investigation | 26.541 → 21.514 (-5.027) | 5 → 4 | 14 → 12 | 45668/38739/6929/1104 → 34628/28358/6270/982 | 0.163229 → 0.140158 (-0.023071) | apply_patch2 find2 read7 run2 update_plan1 → apply_patch1 find2 read6 run2 update_plan1 |
| 20 requests_charset | 22.432 → 21.979 (-0.453) | 4 → 5 | 7 → 7 | 38591/30691/7900/957 → 43475/37154/6321/916 | 0.157541 → 0.146164 (-0.011377) | apply_patch2 grep1 read2 run2 → apply_patch2 grep1 read2 run2 |
| 22 valkey_util | 34.347 → 30.208 (-4.139) | 5 → 5 | 10 → 10 | 54022/45227/8795/1516 → 54577/45683/8894/1506 | 0.208977 → 0.209923 (+0.000946) | apply_patch2 find1 grep3 read1 run3 → apply_patch2 find1 grep3 read1 run3 |
| 24 parcel_windows | 19.740 → 18.384 (-1.356) | 4 → 4 | 7 → 7 | 34013/28370/5643/769 → 33379/28012/5367/673 | 0.123250 → 0.115332 (-0.007918) | apply_patch2 read3 run2 → apply_patch2 read3 run2 |
| 26 missing_approval | 4.862 → 5.309 (+0.447) | 2 → 2 | 1 → 1 | 14643/11091/3552/45 → 14637/11089/3548/42 | 0.048861 → 0.048669 (-0.000192) | read1 → read1 |

Integration changes only the model message formatter and read tool description. Two new tests failed before the change. Focused read, protocol, Codex and compaction tests, make local and make test passed (raw-validation-1227/{red,full}.log). Installed files matched and a real installed read retained truncation and actual range. To roll back restore result.content directly in protocol.tool_result_message and the old description in tool_registry.lua, remove corresponding test_tool_protocol.lua cases, then make local and make test.

## [Original prefix checkpoint](../../evals/theories/frozen/warm_checkpoint_1227.json)

Drop. Traces 770364 at 10:6 and 1157054 at 10:3, 20:7 and 32:8 had 131196–149683 summary input tokens with only 3840 cached (deferred-1227/costcomp.py). Native prefix replay with final static developer instruction and tool_choice none reused 33397/33997 on Click vs 3840/31818. Cost fell 28.91% but elapsed rose 24.18%, exceeding 20% tolerance. Checkpoint took 10.04s vs 7.20s and produced 420 vs 329 tokens. More investigation also contributed. Both preserved the ticket and file restriction, passed regression and hidden checks with red/green runs. Four successful grades and regrades including arithmetic, $1.274630, warm-checkpoint-1227. Includes real paid review of supplied sources, forced compaction and follow-up task. This screen and the next use the original baseline before the range change.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 3.025 → 3.279 (+0.254) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7250/3840/3410/5 | 0.038200 → 0.038190 (-0.000010) | — → — |
| 2 click_options | 26.657 → 33.104 (+6.447) | 6 → 6 | 9 → 10 | 101909/41178/60731/1037 → 105012/68002/37010/1196 | 0.700338 → 0.497902 (-0.202436) | apply_patch2 grep2 read3 run2 → apply_patch2 grep3 read3 run2 |

## [Compact native handoff](../../evals/theories/frozen/brief_checkpoint_1227.json)

Advance. brief-checkpoint-1227 total $1.043993, four grades and independent regrades passed. Preserved helper, scope, ticket and red/green verification. The new checkpoint uses a compact directive with unchanged obligation rules instead of forcing empty sections. Large default Astra prefixes only (at least 12000 estimated tokens). Requests coding cost down 37.10%, time down 10.14%. Checkpoint output 337 → 256, cached input 3840/23241 → 24824/25278. One fewer model round also contributed.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 3.146 → 2.747 (-0.399) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7251/3840/3411/5 | 0.038200 → 0.038200 (+0.000000) | — → — |
| 2 requests_charset | 33.773 → 30.348 (-3.425) | 7 → 6 | 7 → 7 | 96651/47952/48699/1181 → 87354/62171/25183/1192 | 0.593992 → 0.373601 (-0.220391) | apply_patch2 grep1 read2 run2 → apply_patch2 grep1 read2 run2 |

## [Combined validation against original default](../../evals/theories/frozen/checkpoint_validation_1227.json)

**Adopt for large Astra checkpoints.** Measured the two changes together against the original default, with hosted search available. No savings from the earlier opt-in switch included. checkpoint-validation-1227, 12 independent runs, 537.483s, 77 model calls, 171 tool operations, $5.604834 including arithmetic controls. Twelve successful grades and separate regrades, no missing usage, failed edits or task failures. Total model-trial proxy this session **$13.737459** including dropped screens and controls.

Two projects and two rounds, reversing arm order. Each task includes a paid review of a supplied source snapshot plus native inspection in the checkout, a forced checkpoint, a follow-up coding request and final verified report. Users supplied the same context to each arm. The first two model responses, the summary and all subsequent calls are charged. No shared paid prefill or free warmup. This isolates work crossing a checkpoint. It cannot estimate how often real users reach that boundary.

- Orders cost $1.731849 → $1.392982 (-19.57%), 171.651 → 165.172s. Actual BEGIN IMMEDIATE answer grounded in source. Preserved ORD-512 and test prohibition. Only orders/ Python sources changed. All 52 supplied tests after edits plus independent migration and cancellation checks passed.
- Valkey cost $1.382085 → $0.945118 (-31.62%), 103.391 → 85.246s. Actual unsigned long long answer grounded in header. Preserved VK-258 and header prohibition. Verified C regression against original and patched implementations including hidden cases and checked git diff --check.
- Pooled over four correct coding sessions per arm, $3.113934 → $2.338100 ($0.77848 → $0.58453 per success, **-24.91%**), 275.042 → 250.418s (-8.95%). 37 → 36 model calls, 89 → 82 tool operations, 4–7 nonfinal messages with visible text per session. Input 673318 → 612247, cached 473294 → 487480, uncached 200024 → 124767, output 12808 → 12059.
- Checkpoint-only proxy $0.754180 → $0.154970. Actual cached input 15360/81782 → 90090/92438, 97% or better reuse on each treatment. This accounts for $0.599210 of the $0.775834 difference. Other work also varied, including extra calls and slower completion on the first Orders pair. No isolated causal split between the two changes.
- All four pairs cheaper. Rounds saved 28.76% and 20.85%. Both arm orders improved on cost. Paired hierarchical bootstrap (report.py, seed 122757, 20000 draws) central 95% intervals for savings 18.37–34.21% cost and -3.94–24.21% elapsed. The point estimate clears 20%, the lower bound does not. Only two distinct long workflows. No reliable claim of faster wall time or 20% on short tasks.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 2.782 → 3.185 (+0.403) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7250/3840/3410/5 | 0.038200 → 0.038190 (-0.000010) | — → — |
| 2 multifile_order_cancellation_fixed_tests | 79.408 → 85.365 (+5.957) | 9 → 11 | 32 → 29 | 180302/128139/52163/4206 → 178541/147221/31320/4211 | 0.860069 → 0.670971 (-0.189098) | apply_patch10 find1 grep1 read18 run1 update_plan1 → apply_patch11 find2 grep1 read13 run1 update_plan1 |
| 4 valkey_util | 56.648 → 39.489 (-17.159) | 11 → 8 | 16 → 11 | 183232/133516/49716/2195 → 134876/107410/27466/1742 | 0.740426 → 0.469170 (-0.271256) | apply_patch2 find1 grep4 read5 run3 update_plan1 → apply_patch2 find1 grep3 read2 run3 |
| 6 simple_prompt | 3.154 → 2.902 (-0.252) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7252/3840/3412/5 | 0.038200 → 0.038210 (+0.000010) | — → — |
| 8 multifile_order_cancellation_fixed_tests | 92.243 → 79.807 (-12.436) | 9 → 9 | 31 → 33 | 178056/125820/52236/4472 → 166227/127251/38976/4100 | 0.871780 → 0.722011 (-0.149769) | apply_patch10 find1 grep2 read16 run1 update_plan1 → apply_patch10 find2 grep1 read18 run1 update_plan1 |
| 10 valkey_util | 46.743 → 45.757 (-0.986) | 8 → 8 | 10 → 9 | 131728/85819/45909/1935 → 132603/105598/27005/2006 | 0.641659 → 0.475948 (-0.165711) | apply_patch2 find1 grep4 read1 run2 → apply_patch2 find1 grep3 read1 run2 |

### Limits and rollback

Forced boundaries used 18k–26k input summaries. Natural 150k compactions, very long tool histories, cold caches, repeated compactions and other providers may behave differently. Both formats sometimes described a delivered review answer as still pending. This did not cause repeated work in the follow-ups. The smaller prompt retains the obligations, previous summary, operational evidence, non-goals and limits, but no short evaluation can guarantee recall. No changes to when LCA compacts, user reasoning effort, permissions, native tools on ordinary calls, or cancellation.

The default Astra path reuses the session prompt and message prefix at 12000 estimated history tokens or more. Only a fixed summary instruction is appended as developer text. Summary requests disable execution with tool_choice none. Small histories, other models and restricted tool scopes retain flattened summaries. The explicit tool scope now propagates to the summary provider too. Tests cover the size boundary, settings, protected scope and prompt structure. Installed mocks in checkpoint-validation-1227/installed/compare.py matched ten serialized requests after normalizing session cache keys, paths and JSON object order. See report.log, stats.csv, grader.log, mock.log, runs.log and cell-* alongside the frozen tree.

Rollback the checkpoint path independently by reverting only the replay branch and prompt changes in compaction.lua, checkpoint_instruction handling in providers/codex.lua and the large-checkpoint test in test_compaction.lua. Keep pre-existing work intact. Rebuild and rerun make local and make test.

Final verification passed focused suites, make local, all 68 make test checks and git diff --check. The four installed runtime modules match the checkout. Frozen registrations matched the external study copies.
