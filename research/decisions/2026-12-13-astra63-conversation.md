# Conversational verification and review · 13 December 2026

Astra 6.3 high, priority. Each screen had six serial launches. All twelve passed the original and independent grades. These are mechanism checks with one pair per task. Neither justifies a default change.

Evidence lives under `~/.local/state/lca/experiments/astra63-{natural,review}-1213`, including frozen arms, launch order, requests, responses, trajectories, workspaces and separate regrades. Rows follow launch order. Changes subtract the paired baseline. Input includes cache hits. The proxy weights uncached input, cached input and output at 10, 1 and 50 per million respectively. Elapsed time includes provider variance.

## [Natural registration](../../evals/theories/frozen/astra63_natural_1213.json)

**Drop the extra batching prompt.** Both arms found the project check from ordinary fix requests and ran 36 tests at a time. The treatment still separated edit and run in smart2 (responses 3 and 4) and smart4 (3 and 4, then 6 and 7). Both recovered from the second defect. Coding responses rose from 12 to 13. The issue here was scheduling the check once chosen.

| Cell | Arm | Task | Responses | Tools | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 7625 | 0 | 7625 | 5 | 2.266 | 0.0765 |  |
| 1 | smart | simple_prompt | 1 | 0 | 7697 | 3840 | 3857 | 5 | 1.8 | 0.04266 |  |
| | | Change | 0 | 0 | 72 | 3840 | -3768 | 0 | -0.466 | -0.03384 | |
| 2 | smart | windows | 5 | 5 | 48820 | 40704 | 8116 | 428 | 14.775 | 0.143264 | grep 2, read 1, apply_patch 1, run 1 |
| 3 | base | windows | 5 | 6 | 52790 | 43520 | 9270 | 440 | 14.697 | 0.15822 | grep 2, read 2, apply_patch 1, run 1 |
| | | Change | 0 | -1 | -3970 | -2816 | -1154 | -12 | 0.078 | -0.014956 | |
| 4 | smart | combined | 8 | 9 | 83392 | 73088 | 10304 | 733 | 27.545 | 0.212778 | grep 3, update_plan 1, apply_patch 2, run 2, read 1 |
| 5 | base | combined | 7 | 9 | 73282 | 63104 | 10178 | 756 | 24.383 | 0.202684 | grep 3, update_plan 1, apply_patch 2, run 2, read 1 |
| | | Change | 1 | 0 | 10110 | 9984 | 126 | -23 | 3.162 | 0.010094 | |

## [Review registration](../../evals/theories/frozen/astra63_review_1213.json)

**Drop the context reset for this review task.** With tools disabled, both reviewers found the short-input counterexample and accepted the clean implementation. The grader executed the proposed example. A synthetic author history claiming success did not change the verdict here. This tiny tie says little about longer reviews or the value of review itself.

| Cell | Arm | Task | Responses | Tools | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 2308 | 0 | 2308 | 5 | 1.959 | 0.02333 |  |
| 1 | fresh | simple_prompt | 1 | 0 | 2307 | 0 | 2307 | 5 | 2.091 | 0.02332 |  |
| | | Change | 0 | 0 | -1 | 0 | -1 | 0 | 0.132 | -1e-05 | |
| 2 | base | review_bug | 1 | 0 | 2470 | 0 | 2470 | 28 | 1.656 | 0.0261 |  |
| 3 | fresh | review_bug | 1 | 0 | 2417 | 0 | 2417 | 25 | 1.794 | 0.02542 |  |
| | | Change | 0 | 0 | -53 | 0 | -53 | -3 | 0.138 | -0.00068 | |
| 4 | fresh | review_clean | 1 | 0 | 2410 | 0 | 2410 | 13 | 2.213 | 0.02475 |  |
| 5 | base | review_clean | 1 | 0 | 2462 | 0 | 2462 | 13 | 1.697 | 0.02527 |  |
| | | Change | 0 | 0 | -52 | 0 | -52 | 0 | 0.516 | -0.00052 | |

## [Model-selected patch check](../../evals/theories/frozen/astra63_choice_1213.json)

**Adopt the optional model argument in ordinary sessions.** No interactive setting. The model chooses a command on the final patch when it knows a fast focused local check. The existing run executor returns its result alongside the edit. An explicit one-shot command takes priority. Suitability is model judgment, with no guarantee of abstention on ambiguous requests.

All 16 launches passed independent grading, including four arithmetic controls. Across six coding pairs (three seeded tasks twice), the model used inline verification in all six treatment runs. Both arms executed eight checks, with no duplicates. Both repaired the follow-up failure twice. All twelve final source files had the same hash prefix 1569ad8018. Running upstream discovery once on that shared result reported 826 tests with six skips and no failures.

Coding responses fell from 31 to 25, with no aggregate regression by task. Input fell from 308012 to 246295, mostly cached. Uncached input went from 49580 to 49175. Output went from 2908 to 2737. Elapsed time went from 92.118 to 88.888 seconds and proxy cost from 0.899632 to 0.825720. The paired bootstrap upper ratios were 1.022 for time and 0.965 for cost. Speed remains uncertain. These short Python tasks supplied a focused check in project guidance. Generalization to unfamiliar repositories and long tasks remains open.

Local installation, focused regressions and full suite passed. Evidence and analysis are under `~/.local/state/lca/experiments/astra63-choice-1213`. Same units as above.

| Cell | Arm | Task | Responses | Tools | Checks | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7626 | 3840 | 3786 | 5 | 2.187 | 0.04195 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7697 | 3840 | 3857 | 5 | 2.572 | 0.04266 |  |
| | | Change | 0 | 0 | 0 | 71 | 0 | 71 | 0 | 0.385 | 0.00071 | |
| 2 | base | combined | 7 | 9 | 2 | 73819 | 63744 | 10075 | 741 | 23.081 | 0.201544 | grep 3, update_plan 1, apply_patch 2, run 2, read 1 |
| 3 | verify | combined | 5 | 8 | 2 | 51565 | 41728 | 9837 | 666 | 20.219 | 0.173398 | grep 3, apply_patch 2, run 2, read 1 |
| | | Change | -2 | -1 | 0 | -22254 | -22016 | -238 | -75 | -2.862 | -0.028146 | |
| 4 | base | splits | 4 | 4 | 1 | 37969 | 30848 | 7121 | 318 | 10.599 | 0.117958 | grep 2, apply_patch 1, run 1 |
| 5 | verify | splits | 3 | 4 | 1 | 28337 | 21504 | 6833 | 302 | 9.909 | 0.104934 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -9632 | -9344 | -288 | -16 | -0.69 | -0.013024 | |
| 6 | verify | windows | 4 | 5 | 1 | 38551 | 29696 | 8855 | 375 | 13.561 | 0.136996 | grep 2, read 1, apply_patch 1, run 1 |
| 7 | base | windows | 4 | 4 | 1 | 36649 | 29312 | 7337 | 351 | 12.521 | 0.120232 | grep 2, apply_patch 1, run 1 |
| | | Change | 0 | 1 | 0 | 1902 | 384 | 1518 | 24 | 1.04 | 0.016764 | |
| 8 | verify | simple_prompt | 1 | 0 | 0 | 7697 | 3840 | 3857 | 5 | 2.879 | 0.04266 |  |
| 9 | base | simple_prompt | 1 | 0 | 0 | 7627 | 3840 | 3787 | 5 | 1.838 | 0.04196 |  |
| | | Change | 0 | 0 | 0 | 70 | 0 | 70 | 0 | 1.041 | 0.0007 | |
| 10 | verify | combined | 6 | 9 | 2 | 60784 | 51712 | 9072 | 712 | 22.458 | 0.178032 | grep 3, update_plan 1, apply_patch 2, run 2, read 1 |
| 11 | base | combined | 7 | 9 | 2 | 72019 | 62208 | 9811 | 778 | 21.765 | 0.199218 | grep 3, update_plan 1, apply_patch 2, run 2, read 1 |
| | | Change | -1 | 0 | 0 | -11235 | -10496 | -739 | -66 | 0.693 | -0.021186 | |
| 12 | base | splits | 4 | 4 | 1 | 37972 | 30848 | 7124 | 317 | 10.008 | 0.117938 | grep 2, apply_patch 1, run 1 |
| 13 | verify | splits | 3 | 4 | 1 | 28326 | 21504 | 6822 | 299 | 11.035 | 0.104674 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -9646 | -9344 | -302 | -18 | 1.027 | -0.013264 | |
| 14 | verify | windows | 4 | 5 | 1 | 38732 | 30976 | 7756 | 383 | 11.706 | 0.127686 | grep 2, read 1, apply_patch 1, run 1 |
| 15 | base | windows | 5 | 5 | 1 | 49584 | 41472 | 8112 | 403 | 14.144 | 0.142742 | grep 2, read 1, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -10852 | -10496 | -356 | -20 | -2.438 | -0.015056 | |
