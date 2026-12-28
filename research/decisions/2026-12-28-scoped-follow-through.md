# Scoped follow-through vs ordinary reconsideration

At c2cd87a with local changes preserved. Prior broad review modified an already working path splitter. The narrower notice avoided that edit while finding malformed times. The question here is whether the narrower wording saves another user intervention on fresh work. Costs and delay are descriptive. Extra tokens are acceptable for a real improvement in completed work. No production change or rollback.

Evidence root ~/.local/state/lca/experiments/critic-1228. Frozen scoped_fresh_1228, scoped_live_1228, scoped_repeat_1228 map to scoped, scoped_live and scoped_repeat. Each directory includes trial.py, replay.json, manifest.json, mock.log, grade.log and runs.log. Inspect branch provider-request files, trajectory.json, grade.json and mutation.log. Fixture builder scoped/fixtures.py checks grader sensitivity with successful and defective source. Grade.log in the other studies is a copy of these fixture checks. The live run starts from stubs. The nested check has separate controls in scoped_repeat/nested.log. Costs are USD proxy at 10/1/50 per million uncached/cached/output tokens. Time includes the driver, excludes external grades. Arithmetic controls do not receive the notice. Timing from overlapping studies may vary with load.

## Design

Neutral asks the same worker to reconsider its answer and finish authorized work. Treatment uses the prior focused notice verbatim. It asks for a concrete counterexample to an original requirement, a focused reproduction, only demonstrated repairs and no optimization unless requested. The worker sees no grader labels. No additional user approval is simulated. Compare independent checks and the ability of new tests to fail on old source. No human satisfaction measurement.

1. Fresh, scripted handoffs. Both defect seeds and both clean seeds pass the supplied tests. Worker sees exact code and the test receipt. Hidden checks cover daylight-saving transitions in both directions, nil-preserving memoization including zero vs one nil return, CSV control characters and interval merging. Each task has two paired repetitions with order reversed. These are four distinct implementations.
2. Live work. Start from stubs on the two defect task prompts with no seeded mistakes. Freeze the first answer, compare accepting vs applying the scoped check on copies. Both original answers and both reviewed versions passed the registered tests. No extra win on that gate. The review found a new Lua issue in the live code. The time calculation remained intact.
3. Targeted replication. A nested lookup can complete successfully before the caller returns. The caller previously overwrote the first success. Interpret “first successful result” as first to complete. Reentrancy was not called out explicitly. Before new runs freeze a separate multi-return nested check, scoped_repeat/nested.lua. It fails on the original and passes on the reviewed live solution. Compare the same notices against the identical original live workspaces and histories twice in reversed order. Keep original grades intact. posthoc.py runs the stronger check for context only. This selected example cannot establish natural incidence.

## Decision

Keep the scoped check as a candidate for an opt-in thoroughness mode. Do not automatically run it on ordinary requests. In the fresh comparison both notices fixed 4/4 seeded defect instances with effective regression coverage. No additional protected repairs, so the main advancement gate failed. On four clean instances the scoped check made zero edits. Neutral added tests to the clean Lua interval merger twice without changing its implementation. The scoped check reproduced the failure before patching in all four defective instances. The fresh coding total was 116.39s neutral vs 123.65s scoped with 28 model calls each.

The targeted nested test passed its separate gate. Two scoped fixes vs two neutral misses, both scoped regression suites failed with the original implementation restored. Scoped added 13.12 and 16.17 seconds over neutral on the defect. It also added 8.66 and 13.37 seconds on the intact payroll case with no code change. The only observed additional rescue comes from one naturally generated implementation. All four repairs of the earlier scripted Lua defect still fail this new nested check. This suggests the result depends on the starting implementation or what the worker investigates first. Do not combine targeted and fresh success rates. A next useful comparison would evaluate user-selected thoroughness against stopping at the first final across unrelated live work, measuring actual manual follow-ups and unwanted changes.

## Accounting

Total estimated USD 3.142569 over 37 worker sessions, including controls. Tables show neutral → scoped, seconds, model and tool calls, uncached input, cached input, output and USD. Live first attempts are shared between accept and review. No reviewer model separate from the worker. Inspect scoped/checks, scoped/audit and scoped_repeat/audit for verification.

### Fresh
| Round / task | Elapsed s | Calls | Tools | Uncached | Cached | Output | USD |
|---|---|---|---|---|---|---|---|
| 1 simple_prompt | 2.87 → 2.67 | 1 → 1 | 0 → 0 | 3428 → 3430 | 3840 → 3840 | 5 → 5 | 0.03837 → 0.03839 |
| 1 shift_duration | 19.15 → 20.4 | 4 → 4 | 5 → 6 | 4886 → 5250 | 27667 → 28252 | 867 → 877 | 0.119877 → 0.124602 |
| 1 callback_cache | 15.29 → 16.14 | 4 → 4 | 5 → 6 | 4659 → 4996 | 27581 → 28080 | 547 → 621 | 0.101521 → 0.10909 |
| 1 window_merge | 15.94 → 15.14 | 3 → 3 | 4 → 3 | 4861 → 5087 | 19479 → 19587 | 685 → 577 | 0.102339 → 0.099307 |
| 1 export_record | 9.48 → 11.38 | 3 → 3 | 3 → 3 | 4092 → 4478 | 19127 → 19253 | 143 → 358 | 0.067197 → 0.081933 |
| 2 simple_prompt | 3.07 → 2.82 | 1 → 1 | 0 → 0 | 3429 → 3428 | 3840 → 3840 | 5 → 5 | 0.03838 → 0.03837 |
| 2 callback_cache | 17.09 → 16.39 | 4 → 4 | 6 → 6 | 4810 → 4999 | 27803 → 28078 | 645 → 634 | 0.108153 → 0.109768 |
| 2 shift_duration | 18.04 → 17.69 | 4 → 4 | 5 → 6 | 8630 → 5068 | 23738 → 28363 | 773 → 737 | 0.148688 → 0.115893 |
| 2 export_record | 8.18 → 10.73 | 3 → 3 | 3 → 3 | 4093 → 4341 | 19128 → 19268 | 155 → 292 | 0.067808 → 0.077278 |
| 2 window_merge | 13.24 → 15.79 | 3 → 3 | 4 → 3 | 4717 → 4966 | 19472 → 19586 | 541 → 488 | 0.093692 → 0.093646 |

Cost 1.774302

### Live

- 0-1local 11.78206 2 1 5717 12559 512 0.095329
- 0-2local 19.794029 4 4 5819 30877 747 0.126417
- 0base 2.917868 1 0 3428 3840 11 0.03867
- 1base 22.498611 4 5 4932 27018 1086 0.130638
- 2base 20.894616 4 6 4713 27045 968 0.122575

### Targeted replay

| Round / task | Elapsed s | Calls | Tools | Uncached | Cached | Output | USD |
|---|---|---|---|---|---|---|---|
| 1 simple_prompt | 2.72 → 3.37 | 1 → 1 | 0 → 0 | 3431 → 3430 | 3840 → 3840 | 5 → 5 | 0.0384 → 0.03839 |
| 1 shift_duration | 3.82 → 12.48 | 1 → 2 | 0 → 1 | 4871 → 5649 | 3840 → 12559 | 69 → 450 | 0.056 → 0.091549 |
| 1 callback_cache | 4.02 → 17.14 | 1 → 4 | 0 → 4 | 4715 → 5779 | 3840 → 30825 | 75 → 700 | 0.05474 → 0.123615 |
| 2 simple_prompt | 2.42 → 2.57 | 1 → 1 | 0 → 0 | 3429 → 3431 | 3840 → 3840 | 5 → 5 | 0.03838 → 0.0384 |
| 2 callback_cache | 3.52 → 19.69 | 1 → 4 | 0 → 4 | 4716 → 5912 | 3840 → 31086 | 61 → 785 | 0.05405 → 0.129456 |
| 2 shift_duration | 3.52 → 16.89 | 1 → 2 | 0 → 1 | 8713 → 5752 | 0 → 12558 | 72 → 617 | 0.09073 → 0.100928 |

Cost 0.854638
