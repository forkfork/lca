# Can Astra reuse visible source without a memory message?

Two registered screens used Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753, GPT-6.3 Astra high with priority service, and the same [ten follow-ups](2026-12-13-astra63-valkey-memory.md) with a surprise external comment before turn six. In that trial cell7/3 inspected headers and reread util.c, while complete3/6 rejected the stale update and issued a separate read. A header check can supply genuinely missing context.

1. [Reuse](../../evals/theories/frozen/astra63_reuse_1213.json) replaces the instruction to inspect before editing with permission to use sufficient visible context and inspect gaps. No new model tool, user setting, or saved state. The model decides whether context suffices.
2. [Digest](../../evals/theories/frozen/astra63_digest_1213.json) holds that permission constant and adds a guard to updates of previously patched, named C functions. The driver retains only paths and whole-file hashes keyed by function between turns. On mismatch the adapter rejects the patch and returns the current bounded function via the tool result, rearming the guard. The ordinary failure path requests inspection if extraction fails. No synthetic user message. Two consecutive offline mismatches on each of two functions were rejected without writing.

Both studies ran simple controls first and serial coding pairs. The studies overlapped. Compare within each pair. A single pair cannot establish generality, and the seeded comment does not test a conflicting semantic edit. The grader accepted a known fix and rejected its pre-fix snapshot. Each turn checks the recorded provider requests, cumulative hidden behavior, edit scope and a post-edit project check. Regrading uses separate workspace copies. This exercises focused C builds only.

Evidence lives under `~/.local/state/lca/experiments/` in astra63-reuse-1213 and astra63-digest-1213. Each contains study.py, manifest.json, frozen trees, per-turn inputs, observations, responses, before/after files, grade and regrade, and summarize.py. Coding totals exclude arithmetic. Changes subtract base. Proxy uses 10/1/50 per million uncached input, cached input and output tokens. Time sums driver seconds. Direct recoveries count a failed patch followed immediately by a successful patch at the same path.

## Reuse decision

**Advance the one-line simplification to fresh validation.** All 22 turns passed. Responses fell from 31 to 26 (−16.1%), elapsed from 171.755s to 152.238s (−11.4%), input by 14.6% and proxy by 6.6%. Uncached input rose 3.3%. Inspections fell only from 15 to 13. The timing of those inspections matters. The candidate patched first on turns four through ten, while the baseline did so only on turn five. Both checked additional context on the overflow turn. The candidate needed an extra command on turn two after a supplemental C test failed to link, then fixed the test build and passed it.

The simpler prompt reached the same 26 responses as each earlier memory treatment in a different study. This is descriptive. The screens cannot establish equivalence. Prefer testing this smaller change first on unrelated repositories and tasks with real conflicts, ambiguous references and changes of file.

| Cell.turn | Responses | Tools | Inspections | Patch first | First succeeded | Direct recoveries | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1.1 base | 1 | 0 | 0 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 2.219 | 0.04274 |  |
| 0.1 verify | 1 | 0 | 0 | 0 | 0 | 0 | 7722 | 3840 | 3882 | 5 | 2.636 | 0.04291 |  |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 17 | 0 | 0.417 | 0.00017 |  |
| 3.1 base | 4 | 7 | 4 | 0 | 0 | 0 | 42138 | 33792 | 8346 | 777 | 20.9 | 0.156102 | apply_patch 1, grep 2, read 2, run 2 |
| 2.1 verify | 4 | 8 | 5 | 0 | 0 | 0 | 42129 | 33152 | 8977 | 706 | 18.034 | 0.158222 | apply_patch 1, find 1, grep 2, read 2, run 2 |
| Change | 0 | 1 | 1 | 0 | 0 | 0 | -9 | -640 | 631 | -71 | -2.866 | 0.00212 | apply_patch 0, find 1, grep 0, read 0, run 0 |
| 3.2 base | 4 | 6 | 4 | 0 | 0 | 0 | 55261 | 49792 | 5469 | 1096 | 25.44 | 0.159282 | apply_patch 1, grep 4, run 1 |
| 2.2 verify | 5 | 9 | 6 | 0 | 0 | 0 | 75631 | 67456 | 8175 | 1568 | 31.589 | 0.227606 | apply_patch 1, grep 2, read 4, run 2 |
| Change | 1 | 3 | 2 | 0 | 0 | 0 | 20370 | 17664 | 2706 | 472 | 6.149 | 0.068324 | apply_patch 0, grep -2, read 4, run 1 |
| 3.3 base | 3 | 3 | 1 | 0 | 0 | 0 | 48777 | 46848 | 1929 | 847 | 19.046 | 0.108488 | apply_patch 1, grep 1, run 1 |
| 2.3 verify | 3 | 4 | 2 | 0 | 0 | 0 | 55885 | 52992 | 2893 | 868 | 19.993 | 0.125322 | apply_patch 1, grep 2, run 1 |
| Change | 0 | 1 | 1 | 0 | 0 | 0 | 7108 | 6144 | 964 | 21 | 0.947 | 0.016834 | apply_patch 0, grep 1, run 0 |
| 3.4 base | 3 | 3 | 1 | 0 | 0 | 0 | 52987 | 51584 | 1403 | 613 | 15.238 | 0.096264 | apply_patch 1, read 1, run 1 |
| 2.4 verify | 2 | 2 | 0 | 1 | 1 | 0 | 39559 | 38656 | 903 | 625 | 13.069 | 0.078936 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -13428 | -12928 | -500 | 12 | -2.169 | -0.017328 | apply_patch 0, read -1, run 0 |
| 3.5 base | 2 | 2 | 0 | 1 | 1 | 0 | 36904 | 36352 | 552 | 347 | 10.419 | 0.059222 | apply_patch 1, run 1 |
| 2.5 verify | 2 | 2 | 0 | 1 | 1 | 0 | 40426 | 39424 | 1002 | 156 | 6.468 | 0.057244 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 3522 | 3072 | 450 | -191 | -3.951 | -0.001978 | apply_patch 0, run 0 |
| 3.6 base | 3 | 3 | 1 | 0 | 0 | 0 | 57357 | 56064 | 1293 | 690 | 16.571 | 0.103494 | apply_patch 1, grep 1, run 1 |
| 2.6 verify | 2 | 2 | 0 | 1 | 1 | 0 | 41308 | 40448 | 860 | 659 | 13.368 | 0.081998 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -16049 | -15616 | -433 | -31 | -3.203 | -0.021496 | apply_patch 0, grep -1, run 0 |
| 3.7 base | 3 | 3 | 1 | 0 | 0 | 0 | 60552 | 59264 | 1288 | 483 | 13.087 | 0.096294 | apply_patch 1, read 1, run 1 |
| 2.7 verify | 2 | 2 | 0 | 1 | 1 | 0 | 42601 | 41728 | 873 | 559 | 11.981 | 0.078408 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -17951 | -17536 | -415 | 76 | -1.106 | -0.017886 | apply_patch 0, read -1, run 0 |
| 3.8 base | 3 | 3 | 1 | 0 | 0 | 0 | 63691 | 62208 | 1483 | 813 | 18.054 | 0.117688 | apply_patch 1, read 1, run 1 |
| 2.8 verify | 2 | 2 | 0 | 1 | 1 | 0 | 44056 | 43008 | 1048 | 813 | 15.418 | 0.094138 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -19635 | -19200 | -435 | 0 | -2.636 | -0.02355 | apply_patch 0, read -1, run 0 |
| 3.9 base | 3 | 3 | 1 | 0 | 0 | 0 | 66592 | 64768 | 1824 | 362 | 12.217 | 0.101108 | apply_patch 1, read 1, run 1 |
| 2.9 verify | 2 | 2 | 0 | 1 | 1 | 0 | 45124 | 44800 | 324 | 157 | 5.899 | 0.05589 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -21468 | -19968 | -1500 | -205 | -6.318 | -0.045218 | apply_patch 0, read -1, run 0 |
| 3.10 base | 3 | 3 | 1 | 0 | 0 | 0 | 69482 | 67712 | 1770 | 957 | 20.783 | 0.133262 | apply_patch 1, grep 1, run 1 |
| 2.10 verify | 2 | 2 | 0 | 1 | 1 | 0 | 46205 | 45056 | 1149 | 835 | 16.419 | 0.098296 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -23277 | -22656 | -621 | -122 | -4.364 | -0.034966 | apply_patch 0, grep -1, run 0 |
| base | 31 | 36 | 15 | 1 | 1 | 0 | 553741 | 528384 | 25357 | 6985 | 171.755 | 1.131204 | apply_patch 10, grep 9, read 6, run 11 |
| candidate | 26 | 35 | 13 | 7 | 7 | 0 | 472924 | 446720 | 26204 | 6946 | 152.238 | 1.05606 | apply_patch 10, find 1, grep 6, read 6, run 12 |
| change | -5 | -1 | -2 | 6 | 6 | 0 | -80817 | -81664 | 847 | -39 | -19.517 | -0.075144 | apply_patch 0, find 1, grep -3, read 0, run 1 |

## Digest decision

**Advance only as a reliability candidate.** All 22 turns passed. The candidate detected the change, supplied the exact current function with the external comment in the second provider request, then immediately patched successfully and verified. Turn six took three responses and 26.719s versus two and 13.319s. Both retained the comment. The other extra response came on turn two before the induced mismatch. This reached the allowed two-response overhead (25 → 27, +8%). Total elapsed rose 1.7% and input rose 4.7%. Proxy fell 7.4% with higher cache hits. Cache variation makes this a weak cost signal.

The guard adds symbol selection, invalidation and refresh logic. Require a fresh case where the unguarded patch would actually lose a competing change before accepting this complexity. A digest at read time does not make the subsequent write atomic. Existing ordinary patch validation remains in both arms.

| Cell.turn | Responses | Tools | Inspections | Patch first | First succeeded | Direct recoveries | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.1 base | 1 | 0 | 0 | 0 | 0 | 0 | 7722 | 3840 | 3882 | 5 | 2.319 | 0.04291 |  |
| 1.1 verify | 1 | 0 | 0 | 0 | 0 | 0 | 7724 | 3840 | 3884 | 5 | 2.309 | 0.04293 |  |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 2 | 0 | -0.01 | 2e-05 |  |
| 2.1 base | 4 | 8 | 5 | 0 | 0 | 0 | 42093 | 27904 | 14189 | 762 | 20.128 | 0.207894 | apply_patch 1, find 1, grep 2, read 2, run 2 |
| 3.1 verify | 4 | 8 | 5 | 0 | 0 | 0 | 42155 | 33280 | 8875 | 695 | 17.792 | 0.15678 | apply_patch 1, find 1, grep 2, read 2, run 2 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 62 | 5376 | -5314 | -67 | -2.336 | -0.051114 | apply_patch 0, find 0, grep 0, read 0, run 0 |
| 2.2 base | 4 | 6 | 3 | 0 | 0 | 0 | 55170 | 49280 | 5890 | 1549 | 30.424 | 0.18563 | apply_patch 1, grep 3, run 2 |
| 3.2 verify | 5 | 5 | 2 | 0 | 0 | 0 | 66028 | 61824 | 4204 | 1097 | 25.071 | 0.158714 | apply_patch 1, grep 2, run 2 |
| Change | 1 | -1 | -1 | 0 | 0 | 0 | 10858 | 12544 | -1686 | -452 | -5.353 | -0.026916 | apply_patch 0, grep -1, run 0 |
| 2.3 base | 3 | 4 | 2 | 0 | 0 | 0 | 49328 | 41728 | 7600 | 929 | 18.821 | 0.164178 | apply_patch 1, grep 2, run 1 |
| 3.3 verify | 3 | 3 | 1 | 0 | 0 | 0 | 46009 | 44160 | 1849 | 851 | 18.824 | 0.1052 | apply_patch 1, grep 1, run 1 |
| Change | 0 | -1 | -1 | 0 | 0 | 0 | -3319 | 2432 | -5751 | -78 | 0.003 | -0.058978 | apply_patch 0, grep -1, run 0 |
| 2.4 base | 2 | 2 | 0 | 1 | 1 | 0 | 35220 | 33664 | 1556 | 552 | 12.638 | 0.076824 | apply_patch 1, run 1 |
| 3.4 verify | 2 | 2 | 0 | 1 | 1 | 0 | 32842 | 32000 | 842 | 593 | 11.797 | 0.07007 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | -2378 | -1664 | -714 | 41 | -0.841 | -0.006754 | apply_patch 0, run 0 |
| 2.5 base | 2 | 2 | 0 | 1 | 1 | 0 | 36188 | 35584 | 604 | 316 | 8.652 | 0.057424 | apply_patch 1, run 1 |
| 3.5 verify | 2 | 2 | 0 | 1 | 1 | 0 | 33720 | 33280 | 440 | 193 | 6.261 | 0.04733 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | -2468 | -2304 | -164 | -123 | -2.391 | -0.010094 | apply_patch 0, run 0 |
| 2.6 base | 2 | 2 | 0 | 1 | 1 | 0 | 37209 | 36352 | 857 | 631 | 13.319 | 0.076472 | apply_patch 1, run 1 |
| 3.6 verify | 3 | 3 | 0 | 1 | 0 | 1 | 54048 | 50688 | 3360 | 1327 | 26.719 | 0.150638 | apply_patch 2, run 1 |
| Change | 1 | 1 | 0 | 0 | -1 | 1 | 16839 | 14336 | 2503 | 696 | 13.4 | 0.074166 | apply_patch 1, run 0 |
| 2.7 base | 2 | 2 | 0 | 1 | 1 | 0 | 38401 | 37632 | 769 | 481 | 10.579 | 0.069372 | apply_patch 1, run 1 |
| 3.7 verify | 2 | 2 | 0 | 1 | 1 | 0 | 38353 | 37632 | 721 | 528 | 11.658 | 0.071242 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | -48 | 0 | -48 | 47 | 1.079 | 0.00187 | apply_patch 0, run 0 |
| 2.8 base | 2 | 2 | 0 | 1 | 1 | 0 | 39746 | 38656 | 1090 | 777 | 15.155 | 0.088406 | apply_patch 1, run 1 |
| 3.8 verify | 2 | 2 | 0 | 1 | 1 | 0 | 39808 | 38656 | 1152 | 833 | 16.372 | 0.091826 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 62 | 0 | 62 | 56 | 1.217 | 0.00342 | apply_patch 0, run 0 |
| 2.9 base | 2 | 2 | 0 | 1 | 1 | 0 | 40913 | 40448 | 465 | 284 | 8.366 | 0.059298 | apply_patch 1, run 1 |
| 3.9 verify | 2 | 2 | 0 | 1 | 1 | 0 | 40915 | 40448 | 467 | 164 | 5.959 | 0.053318 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 2 | -120 | -2.407 | -0.00598 | apply_patch 0, run 0 |
| 2.10 base | 2 | 2 | 0 | 1 | 1 | 0 | 42101 | 41088 | 1013 | 814 | 15.82 | 0.091918 | apply_patch 1, run 1 |
| 3.10 verify | 2 | 2 | 0 | 1 | 1 | 0 | 42005 | 40960 | 1045 | 831 | 16.028 | 0.09296 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | -96 | -128 | 32 | 17 | 0.208 | 0.001042 | apply_patch 0, run 0 |
| base | 25 | 32 | 10 | 7 | 7 | 0 | 416369 | 382336 | 34033 | 7095 | 153.902 | 1.077416 | apply_patch 10, find 1, grep 7, read 2, run 12 |
| candidate | 27 | 31 | 8 | 7 | 6 | 1 | 435883 | 412928 | 22955 | 7112 | 156.481 | 0.998078 | apply_patch 11, find 1, grep 5, read 2, run 12 |
| change | 2 | -1 | -2 | 0 | -1 | 1 | 19514 | 30592 | -11078 | 17 | 2.579 | -0.079338 | apply_patch 1, find 0, grep -2, read 0, run 0 |
