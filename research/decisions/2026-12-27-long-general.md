# Testing the default at the real automatic compaction boundary

**Reject the extrapolation of the [short checkpoint result](2026-12-27-default-cost.md) to long histories.** Cost and cache gates failed. Installed code finished faster in all four pairs. No runtime change in this test. Retain the earlier result only for the shorter forced-boundary sample.

[Registration](../../evals/theories/frozen/long_general_1227.json) and [final baseline supplement](../../evals/theories/frozen/long_general_tail_1227.json). The $25 guard stopped at $22.871338 after 11 cells. The three completed coding pairs at that point cost $9.713539 → $9.758125 and took 159.808 → 149.705s. Separately authorized $4 supplement ran only the preassigned last baseline ($3.221818), preserving all gates and attempts. Full spend $26.093156, including four arithmetic controls. Standard $10/$1/$50 per million uncached/cached/output, excluding priority markup and grading. No failed model trials or missing usage.

## Workload

Original default versus a copy of the installed combined changes. Same Astra high priority, full tools including hosted search, serial pairs with reversed order on repetition, distinct sessions. The automatic threshold was untouched. Each session started from a constructed multi-turn review history containing 75 Valkey or 111 Requests and urllib3 numbered source excerpts as native command results, with earlier constraints and a later correction. This is a resumed-session stress test. The prior exchanges were scripted from actual code, so no price or timing is assigned to originally creating the history. Both sides paid for a cold live review of the whole history, automatic summary, coding, verification and final answer. The first live turn reached 157121–157738 tokens including output. Every follow-up triggered one real automatic compaction. No forced cut or fabricated usage in paid trials.

All eight coding grades, independent regrades and four controls passed. Both versions answered the source question, retained the protected file and corrected ticket, omitted the superseded identifier in final answers, and passed scope and hidden behavior checks. All runs reproduced regression failures on the original code and verified the fix. Requests ran the documented unittest suite and Valkey compiled the standalone C regression, ran it and checked git diff --check. No changes to protected files. Offline preflight passed 187 tests. Installed modules matched the tested candidate.

## Results

- Requests cost $6.444247 → $6.479687 (+0.55%), elapsed 92.706 → 81.765s (-11.80%).
- Valkey cost $6.491110 → $6.525292 (+0.53%), elapsed 115.084 → 110.116s (-4.32%).
- Coding pooled $12.935357 → $13.004979 (+0.54%), 207.790 → 191.881s (-7.66%), 25 → 27 model calls, 35 → 35 tools. All four pairs faster and more expensive. Hierarchical paired bootstrap across tasks then pairs (seed 122768, 20000 draws) gives central 95% intervals of 0.21–0.86% higher cost and 3.48–11.95% lower elapsed time. Two task families only. Time is secondary.
- Cached checkpoint input 15360/584297 → 27648/610269 (4.53% installed, each below the required 70%). The installed requests shared 539914–613395 exact leading bytes with the preceding request and preserved decoded history through the cut. Provider cache behavior beyond that is unknown. These data do not establish a specific provider limit or cause.
- Checkpoint output 3248 → 1424 tokens, checkpoint model time 72.90 → 44.48s. Subsequent implementation model time rose 103.58 → 118.03s, giving back much of the gain. Checkpoint cost $5.867130 → $5.925058. No demonstrated savings at this scale. Next isolate the short handoff instruction with flattened history versus native history at several lengths, maintaining all scope and verification gates.

Evidence in ~/.local/state/lca/experiments/long-general-1227 includes history.py, tree, frozen manifest, study.py, runs.log, supplement.log, tail_run.py, prefix.log, audit.log, phases.log, report.log, stats.csv and cell directories. Original → installed. Tokens input/cached/uncached/output.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 3.573 → 3.025 (-0.548) | 1 → 1 | 0 → 0 | 7251/3840/3411/5 → 7251/3840/3411/5 | 0.038200 → 0.038200 (+0.000000) | — → — |
| 2 requests_charset | 44.724 → 39.589 (-5.135) | 7 → 6 | 7 → 6 | 380961/73809/307152/1542 → 367809/56223/311586/1215 | 3.222429 → 3.232833 (+0.010404) | apply_patch2 grep1 read2 run2 → apply_patch2 read2 run2 |
| 4 valkey_util | 55.747 → 54.292 (-1.455) | 6 → 7 | 9 → 12 | 371680/66162/305518/2313 → 393436/86099/307337/2165 | 3.236992 → 3.267719 (+0.030727) | apply_patch2 find1 grep2 read1 run3 → apply_patch2 find1 grep3 read2 run3 update_plan1 |
| 6 simple_prompt | 2.997 → 3.130 (+0.133) | 1 → 1 | 0 → 0 | 7252/3840/3412/5 → 7252/3840/3412/5 | 0.038210 → 0.038210 (+0.000000) | — → — |
| 8 valkey_util | 59.337 → 55.824 (-3.513) | 6 → 7 | 11 → 10 | 372558/66668/305890/2571 → 392363/85423/306940/2055 | 3.254118 → 3.257573 (+0.003455) | apply_patch2 find2 grep1 read2 run3 update_plan1 → apply_patch2 find1 grep2 read2 run3 |
| 10 requests_charset | 47.982 → 42.176 (-5.806) | 6 → 7 | 8 → 7 | 366135/59398/306737/1901 → 380785/69294/311491/1253 | 3.221818 → 3.246854 (+0.025036) | apply_patch2 grep1 read3 run2 → apply_patch2 grep1 read2 run2 |
