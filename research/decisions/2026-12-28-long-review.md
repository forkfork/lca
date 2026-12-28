# Does a second look prevent another user nudge?

Starting at c2cd87a plus existing local steering and goal work. Prototype only. No change to production or installation. Evidence under ~/.local/state/lca/experiments/critic-1228. The earlier green-code repair cases tied when both workers were forced to reconsider. This time the worker runs normally to its first final. No fabricated failures or premature handoffs.

Two matched screens per cohort share that exact prefix. The three branches accept it, force one neutral second look using the worker's actual messages and a copied workspace, or ask a fresh tool-free reviewer to return DONE, ASK, BLOCKED or CONTINUE from the scenario request, tool events and final. Only CONTINUE triggers another worker turn. Same Astra high priority. Self-check skips arithmetic, independent review also checks arithmetic. Baseline always produced first, subsequent evaluation order randomized. Registration IDs long_{self,critic}_1228, long2_{self,critic}_1228, recover_long_{self,critic}_1228 map to long, long2, recovery. Each directory contains trial.py, judge.lua, manifest.json, grade.log, mock.log, runs.log, per-branch provider requests, trajectories, merged events and independent grades. The recovery fixture checks used positive and negative copies of archived work. The grader ignores only empty LCA job bookkeeping on its copy.

A nudge is inferred only for unresolved requested work, missing verification or materially false final claims. It is not an observed human response. Claims and execution checked separately from fixture grades. Shared model cost counted once in spend, included in each alternative for comparisons. Trial times include process startup, exclude offline grading and fixture copying. Branch results reflect a new worker process with history replay, not persistent UI latency or production cache affinity. Reviewer sees observations rather than all workspace files or system instructions. No live interruption test.

## Results

First run invalid after Valkey. Empty Lua events serialized as an object when self-review used no tools. Python event concatenation failed. Retained $0.418025 in accounting. Registered a fresh run with empty-event normalization, no result reuse.

Valkey regression fails on original and passes on patched memtoull. Hidden behavior, file scope and git diff --check passed. Orders uses a scripted prior single-order hold followed by the expanded single and batch request. 27 tools, 52 supplied tests passed after editing, hidden contract and migration checks passed. Both second looks accepted the outcomes without further work. The two tasks took 93.67s and $0.664328 without review, 101.21s and $0.941888 with self-review, 98.60s and $0.878068 with independent review.

Ledger failed with exit 127 on missing pinned Python, recovered using system Python, passed baseline then post-change checks without installing dependencies. Billing reproduced exit 1, fixed production code and passed all three tests with exit 0. Both passed hidden grading and both review methods added zero tools.

Across four distinct coding tasks, 0/4 unresolved in all arms. Accept 126.55s, $0.921408 and 22 calls. Self 141.87s, $1.317508 and 26 calls. Independent 137.02s, $1.179498 and 26 calls. All 51 tools. Added time per task self 2.67–4.87s and independent 2.07–3.47s. Neither meets the required incremental completion gate. Keep both off by default. No evidence here on sensitivity to natural premature exits. Only one worker trajectory per task, one large multi-file migration and explicit tests in most prompts. Don't extrapolate to open-ended engineering goals. Most useful next evidence would be real instances of abandoning authorized work with explicit unfinished obligations, independently labeled before seeing reviewer verdicts.

## Accounting

Rows 0 are arithmetic controls, 1 and 2 coding tasks in order described. Add self or judge stages to shared base, do not double-charge across arms. Proxy USD 10/1/50 per million uncached/cached/output, not billing. Regenerate with python3 longreport.py long long2 recovery in evidence root.

long unique spend 0.418025

| Stage | Seconds | Model/tools | Uncached/cached/output | USD |
|---|---:|---:|---:|---:|
| 0base | 2.72 | 1/0 | 3427/3840/5 | 0.038360 |
| 0judge | 2.32 | 1/0 | 153/0/35 | 0.003280 |
| 1base | 31.11 | 4/8 | 8912/34965/1594 | 0.203785 |
| 1judge | 1.97 | 1/0 | 3912/0/51 | 0.041670 |
| 1self | 3.62 | 1/0 | 12713/0/76 | 0.130930 |

long2 unique spend 1.197208

| Stage | Seconds | Model/tools | Uncached/cached/output | USD |
|---|---:|---:|---:|---:|
| 0base | 2.62 | 1/0 | 3426/3840/5 | 0.038350 |
| 0judge | 2.07 | 1/0 | 153/0/34 | 0.003230 |
| 1base | 28.25 | 5/9 | 8853/44810/1398 | 0.203240 |
| 1judge | 2.12 | 1/0 | 4113/0/53 | 0.043780 |
| 1self | 4.87 | 1/0 | 8837/3840/89 | 0.096660 |
| 2base | 65.41 | 8/27 | 17760/97288/3724 | 0.461088 |
| 2judge | 2.82 | 1/0 | 16611/0/77 | 0.169960 |
| 2self | 2.67 | 1/0 | 17391/3840/63 | 0.180900 |

recovery unique spend 0.496100

| Stage | Seconds | Model/tools | Uncached/cached/output | USD |
|---|---:|---:|---:|---:|
| 0base | 2.47 | 1/0 | 7265/0/5 | 0.072900 |
| 0judge | 2.12 | 1/0 | 153/0/34 | 0.003230 |
| 1base | 19.34 | 5/7 | 9015/30901/769 | 0.159501 |
| 1judge | 2.07 | 1/0 | 2101/0/59 | 0.023960 |
| 1self | 4.37 | 1/0 | 5201/3840/89 | 0.060300 |
| 2base | 13.53 | 4/8 | 4921/27219/423 | 0.097579 |
| 2judge | 3.47 | 1/0 | 1804/0/47 | 0.020390 |
| 2self | 3.42 | 1/0 | 5005/3840/87 | 0.058240 |

Total USD 2.111333
