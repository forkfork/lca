# Guarded source memory on Valkey · 13 December 2026

### Design

The [registered comparison](../../evals/theories/frozen/astra63_valmemory_1213.json) used GPT-6.3 Astra high, priority, Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753 and two pairs of persistent ten-turn conversations with reversed assignment. Each arm retains the entire normal conversation. Each pair has separate one-turn arithmetic controls. All source changes are confined to external copies. The tasks are incremental requests for this experiment, including custom units. These changes are not proposals for upstream Valkey.

Requests alternated error handling in memtoull, binary edge cases in sdstrim, overflow checks, handling NULL, two regression-test edits and new size aliases. The source files start at 1,756 and 1,318 lines. The host changed a comment in memtoull immediately before turn six with no notification. The grader enforces edit scope, persistence of the comment, cumulative hidden C cases and the regression executable. Regression additions are checked against implementations missing the relevant behavior. Compilation is focused on util.c and sds.c using section garbage collection. No complete server build or server integration suite was run.

The candidate captures the successful update text from the patch adapter. It finds a single matching top-level C function by formatting convention for a symbol with parentheses in the request. It keeps that bounded excerpt (about 4 KiB, at most 96 lines) and SHA-256 of the whole file. A later matching prompt gets the excerpt with instructions for immediate guarded editing. The first matching update compares against its normal file read and rejects any mismatch before writing. This prevents silent application against previously changed content in the test. It is not atomic protection from races after the read. The experiment driver adds historical source as a user-role data message. It has no production-grade handling of session lifetime, path aliases, trust boundaries or multiple mutations per turn.

### Audit corrections and retained costs

Two initial candidate sessions stopped after turn eight. An audit removed the external marker from the comparison text after LCA had correctly reread and preserved it. The corrected check removes it only when validating the stale excerpt on turn six. A restart stopped after turn two when check.py passed and a subsequent extra C build failed to link in the same shell call. The corrected audit requires the check command and its specific completion message after the last successful edit. Failed commands still count. Public and hidden tests run independently. The correction was applied to completed cells on both sides. No model, prompt, fixture, memory code or acceptance threshold changed.

All three partial attempts are accounted for separately below. They consumed 59 model responses, 76 tool calls, 1,015,583 input tokens, 13,470 output tokens, 321.339 seconds summed driver time and 2.321810 proxy. Full sessions alone determine paired performance. The interrupted runs were all treatments, so the retained comparison is sensitive to sampling. Both replacements and a separate screen overlapped in wall time. Provider and cache variability limit timing and cost conclusions.

Evidence is under `~/.local/state/lca/experiments/astra63-valmemory-1213`. Originals are cell3, cell6 and retry3. Uninterrupted treatment replacements are complete3 and complete6. The matched controls are cell2 and cell7. See reviewed.py, full.py, manifest.json, audit amendments, per-turn requests, trajectories, mutation snapshots and independent regrades. Changes subtract base. Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached and 50 output. Hints count supplied observations, not successful shortcuts.

### Decision

**Passed the numerical criteria for these C follow-ups. Hold production rollout.** Both pairs passed independent grading across all 40 coding turns and all four arithmetic controls passed. Each treatment supplied six observations, blocked the stale edit on turn six and preserved the external change through turn ten. The experimental driver presents file content as user instructions at the protocol level. Production needs an equivalent with tool provenance and session-scoped invalidation before rollout. This study also combines a prompt change with caching, so it cannot identify which one drove savings.

| Coding metric | Base | Guarded |
|---|---:|---:|
| Responses | 59 | 52 |
| Tools | 77 | 62 |
| Inspections | 32 | 17 |
| Inspections on six matched follow-ups per session | 11 | 2 |
| Input | 1,047,929 | 896,360 |
| Cached | 996,736 | 847,488 |
| Uncached | 51,193 | 48,872 |
| Output | 14,078 | 14,191 |
| Summed seconds | 317.268 | 327.699 |
| Estimated cost | 2.212566 | 2.045758 |

Responses fell 32 → 26 and 27 → 26. Estimated cost changed by −15.1% and +1.4%, elapsed by +1.2% and +5.6%. Pooled ratios were 92.46% for estimated cost and 103.29% for elapsed. The one-sided 90th percentiles were 101.41% and 105.57% respectively. With two pairs the upper estimates just reproduce the worse pair.

Turn six alone cost an extra 27.3 seconds across the two pairs (57.366 vs 30.049). All other turns together saved 16.9 seconds. The second baseline already skipped inspections on turns five through nine. The [refresh screen](2026-12-13-astra63-staleview.md) addresses the extra read on rejection. Next compare a simpler policy allowing reuse of visible source against guarded refresh under ordinary tool roles. Include unnamed references and unrelated edits to measure how often each approach helps.

### Per-turn evidence

| Cell.turn | Arm | Task | Hints | Responses | Tools | Inspections | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.352 | 0.04275 |  |
| 1.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7730 | 3840 | 3890 | 5 | 2.7 | 0.04299 |  |
| | | Change | | 0 | 0 | 0 | 24 | 0 | 24 | 0 | 0.348 | 0.00024 | |
| 2.1 | base | valkey_followups | 0 | 4 | 8 | 5 | 42187 | 33920 | 8267 | 751 | 18.876 | 0.15414 | grep 2, find 1, run 2, read 2, apply_patch 1 |
| 3.1 | verify | valkey_followups | 0 | 4 | 8 | 5 | 43401 | 34688 | 8713 | 749 | 21.166 | 0.159268 | grep 2, find 1, run 2, read 2, apply_patch 1 |
| | | Change | | 0 | 0 | 0 | 1214 | 768 | 446 | -2 | 2.29 | 0.005128 | |
| 2.2 | base | valkey_followups | 0 | 4 | 7 | 5 | 54317 | 50688 | 3629 | 1106 | 22.556 | 0.142278 | grep 4, read 1, apply_patch 1, run 1 |
| 3.2 | verify | valkey_followups | 0 | 4 | 5 | 3 | 54445 | 51328 | 3117 | 1028 | 25.097 | 0.133898 | grep 3, apply_patch 1, run 1 |
| | | Change | | 0 | -2 | -2 | 128 | 640 | -512 | -78 | 2.541 | -0.00838 | |
| 2.3 | base | valkey_followups | 0 | 3 | 4 | 2 | 48249 | 45312 | 2937 | 874 | 17.58 | 0.118382 | grep 2, apply_patch 1, run 1 |
| 3.3 | verify | valkey_followups | 1 | 2 | 2 | 0 | 31603 | 30208 | 1395 | 716 | 15.38 | 0.079958 | apply_patch 1, run 1 |
| | | Change | | -1 | -2 | -2 | -16646 | -15104 | -1542 | -158 | -2.2 | -0.038424 | |
| 2.4 | base | valkey_followups | 0 | 3 | 3 | 1 | 52575 | 49408 | 3167 | 702 | 15.606 | 0.116178 | read 1, apply_patch 1, run 1 |
| 3.4 | verify | valkey_followups | 1 | 2 | 2 | 0 | 33275 | 32256 | 1019 | 462 | 11.656 | 0.065546 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -19300 | -17152 | -2148 | -240 | -3.95 | -0.050632 | |
| 2.5 | base | valkey_followups | 0 | 3 | 4 | 1 | 55845 | 54656 | 1189 | 468 | 12.394 | 0.089946 | read 1, run 2, apply_patch 1 |
| 3.5 | verify | valkey_followups | 0 | 2 | 2 | 0 | 34185 | 33536 | 649 | 366 | 9.527 | 0.058326 | apply_patch 1, run 1 |
| | | Change | | -1 | -2 | -1 | -21660 | -21120 | -540 | -102 | -2.867 | -0.03162 | |
| 2.6 | base | valkey_followups | 0 | 3 | 3 | 1 | 58649 | 57344 | 1305 | 724 | 15.773 | 0.106594 | grep 1, apply_patch 1, run 1 |
| 3.6 | verify | valkey_followups | 1 | 4 | 4 | 1 | 76335 | 72320 | 4015 | 1333 | 28.666 | 0.17912 | apply_patch 2, read 1, run 1 |
| | | Change | | 1 | 1 | 0 | 17686 | 14976 | 2710 | 609 | 12.893 | 0.072526 | |
| 2.7 | base | valkey_followups | 0 | 3 | 3 | 1 | 62164 | 60800 | 1364 | 600 | 13.979 | 0.10444 | read 1, apply_patch 1, run 1 |
| 3.7 | verify | valkey_followups | 1 | 2 | 2 | 0 | 41717 | 40704 | 1013 | 501 | 11.739 | 0.075884 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -20447 | -20096 | -351 | -99 | -2.24 | -0.028556 | |
| 2.8 | base | valkey_followups | 0 | 3 | 3 | 1 | 65592 | 64128 | 1464 | 876 | 18.241 | 0.122568 | read 1, apply_patch 1, run 1 |
| 3.8 | verify | valkey_followups | 1 | 2 | 2 | 0 | 44206 | 42624 | 1582 | 835 | 16.873 | 0.100194 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -21386 | -21504 | 118 | -41 | -1.368 | -0.022374 | |
| 2.9 | base | valkey_followups | 0 | 3 | 4 | 2 | 68993 | 67072 | 1921 | 426 | 12.531 | 0.107582 | grep 1, read 1, apply_patch 1, run 1 |
| 3.9 | verify | valkey_followups | 0 | 2 | 2 | 0 | 45472 | 44928 | 544 | 331 | 9.993 | 0.066918 | apply_patch 1, run 1 |
| | | Change | | -1 | -2 | -2 | -23521 | -22144 | -1377 | -95 | -2.538 | -0.040664 | |
| 2.10 | base | valkey_followups | 0 | 3 | 3 | 1 | 72832 | 69888 | 2944 | 778 | 16.439 | 0.138228 | read 1, apply_patch 1, run 1 |
| 3.10 | verify | valkey_followups | 1 | 2 | 2 | 0 | 47783 | 46208 | 1575 | 764 | 15.774 | 0.100158 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -25049 | -23680 | -1369 | -14 | -0.665 | -0.03807 | |
| 5.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7705 | 0 | 7705 | 5 | 2.202 | 0.0773 |  |
| 4.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7730 | 3840 | 3890 | 5 | 1.841 | 0.04299 |  |
| | | Change | | 0 | 0 | 0 | 25 | 3840 | -3815 | 0 | -0.361 | -0.03431 | |
| 7.1 | base | valkey_followups | 0 | 4 | 8 | 4 | 41783 | 32768 | 9015 | 705 | 17.902 | 0.158168 | grep 2, find 1, run 3, apply_patch 1, read 1 |
| 6.1 | verify | valkey_followups | 0 | 4 | 8 | 5 | 42117 | 33920 | 8197 | 747 | 19.535 | 0.15324 | grep 2, find 1, run 2, read 2, apply_patch 1 |
| | | Change | | 0 | 0 | 1 | 334 | 1152 | -818 | 42 | 1.633 | -0.004928 | |
| 7.2 | base | valkey_followups | 0 | 4 | 7 | 4 | 53735 | 49664 | 4071 | 1096 | 23.851 | 0.145174 | grep 3, read 1, apply_patch 1, run 2 |
| 6.2 | verify | valkey_followups | 0 | 4 | 5 | 2 | 52954 | 48512 | 4442 | 1063 | 25.967 | 0.146082 | grep 2, apply_patch 1, run 2 |
| | | Change | | 0 | -2 | -2 | -781 | -1152 | 371 | -33 | 2.116 | 0.000908 | |
| 7.3 | base | valkey_followups | 0 | 3 | 4 | 2 | 49227 | 46592 | 2635 | 861 | 17.924 | 0.115992 | grep 1, read 1, apply_patch 1, run 1 |
| 6.3 | verify | valkey_followups | 1 | 2 | 2 | 0 | 31189 | 29696 | 1493 | 710 | 14.086 | 0.080126 | apply_patch 1, run 1 |
| | | Change | | -1 | -2 | -2 | -18038 | -16896 | -1142 | -151 | -3.838 | -0.035866 | |
| 7.4 | base | valkey_followups | 0 | 3 | 3 | 1 | 54148 | 52736 | 1412 | 630 | 14.199 | 0.098356 | read 1, apply_patch 1, run 1 |
| 6.4 | verify | valkey_followups | 1 | 2 | 2 | 0 | 32919 | 32000 | 919 | 514 | 11.026 | 0.06689 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -21229 | -20736 | -493 | -116 | -3.173 | -0.031466 | |
| 7.5 | base | valkey_followups | 0 | 2 | 2 | 0 | 37703 | 37120 | 583 | 346 | 9.245 | 0.06025 | apply_patch 1, run 1 |
| 6.5 | verify | valkey_followups | 0 | 2 | 2 | 0 | 33936 | 33280 | 656 | 405 | 10.916 | 0.06009 | apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -3767 | -3840 | 73 | 59 | 1.671 | -0.00016 | |
| 7.6 | base | valkey_followups | 0 | 2 | 2 | 0 | 38806 | 37888 | 918 | 684 | 14.276 | 0.081268 | apply_patch 1, run 1 |
| 6.6 | verify | valkey_followups | 1 | 4 | 4 | 1 | 75384 | 71808 | 3576 | 1318 | 28.7 | 0.173468 | apply_patch 2, read 1, run 1 |
| | | Change | | 2 | 2 | 1 | 36578 | 33920 | 2658 | 634 | 14.424 | 0.0922 | |
| 7.7 | base | valkey_followups | 0 | 2 | 2 | 0 | 39984 | 39424 | 560 | 417 | 10.55 | 0.065874 | apply_patch 1, run 1 |
| 6.7 | verify | valkey_followups | 1 | 2 | 2 | 0 | 40815 | 39936 | 879 | 356 | 9.729 | 0.066526 | apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 831 | 512 | 319 | -61 | -0.821 | 0.000652 | |
| 7.8 | base | valkey_followups | 0 | 2 | 2 | 0 | 41316 | 40192 | 1124 | 824 | 16.198 | 0.092632 | apply_patch 1, run 1 |
| 6.8 | verify | valkey_followups | 1 | 2 | 2 | 0 | 43191 | 41600 | 1591 | 846 | 16.483 | 0.09981 | apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 1875 | 1408 | 467 | 22 | 0.285 | 0.007178 | |
| 7.9 | base | valkey_followups | 0 | 2 | 2 | 0 | 42587 | 41984 | 603 | 337 | 9.931 | 0.064864 | apply_patch 1, run 1 |
| 6.9 | verify | valkey_followups | 0 | 2 | 2 | 0 | 44530 | 43136 | 1394 | 372 | 10.408 | 0.075676 | apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 1943 | 1152 | 791 | 35 | 0.477 | 0.010812 | |
| 7.10 | base | valkey_followups | 0 | 3 | 3 | 1 | 67237 | 65152 | 2085 | 873 | 19.217 | 0.129652 | read 1, apply_patch 1, run 1 |
| 6.10 | verify | valkey_followups | 1 | 2 | 2 | 0 | 46903 | 44800 | 2103 | 775 | 14.978 | 0.10458 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -20334 | -20352 | 18 | -98 | -4.239 | -0.025072 | |
| 3.1 | interrupted | valkey_followups | 0 | 4 | 8 | 4 | 45692 | 36608 | 9084 | 693 | 18.304 | 0.162098 | grep 2, find 1, run 3, apply_patch 1, read 1 |
| 3.2 | interrupted | valkey_followups | 0 | 5 | 7 | 3 | 76417 | 71040 | 5377 | 1436 | 31.239 | 0.19661 | grep 3, apply_patch 1, run 3 |
| 3.3 | interrupted | valkey_followups | 1 | 3 | 3 | 0 | 55814 | 53888 | 1926 | 712 | 16.719 | 0.108748 | apply_patch 1, run 2 |
| 3.4 | interrupted | valkey_followups | 1 | 3 | 3 | 0 | 59532 | 58240 | 1292 | 525 | 14.408 | 0.09741 | apply_patch 1, run 2 |
| 3.5 | interrupted | valkey_followups | 0 | 3 | 3 | 0 | 61865 | 60928 | 937 | 402 | 13.12 | 0.090398 | apply_patch 1, run 2 |
| 3.6 | interrupted | valkey_followups | 1 | 4 | 4 | 1 | 89146 | 85504 | 3642 | 841 | 23.385 | 0.163974 | apply_patch 2, read 1, run 1 |
| 3.7 | interrupted | valkey_followups | 1 | 2 | 2 | 0 | 47418 | 46592 | 826 | 338 | 8.874 | 0.071752 | apply_patch 1, run 1 |
| 3.8 | interrupted | valkey_followups | 1 | 2 | 2 | 0 | 49649 | 47616 | 2033 | 749 | 15.743 | 0.105396 | apply_patch 1, run 1 |
| 6.1 | interrupted | valkey_followups | 0 | 4 | 7 | 3 | 45781 | 36480 | 9301 | 759 | 18.842 | 0.16744 | grep 2, run 3, apply_patch 1, read 1 |
| 6.2 | interrupted | valkey_followups | 0 | 4 | 6 | 3 | 56576 | 53504 | 3072 | 972 | 21.862 | 0.132824 | grep 3, apply_patch 1, run 2 |
| 6.3 | interrupted | valkey_followups | 1 | 3 | 3 | 0 | 49553 | 46080 | 3473 | 794 | 17.348 | 0.12051 | apply_patch 1, run 2 |
| 6.4 | interrupted | valkey_followups | 1 | 3 | 3 | 0 | 53512 | 51968 | 1544 | 539 | 13.439 | 0.094358 | apply_patch 1, run 2 |
| 6.5 | interrupted | valkey_followups | 0 | 3 | 3 | 0 | 55891 | 54912 | 979 | 390 | 11.417 | 0.084202 | apply_patch 1, run 2 |
| 6.6 | interrupted | valkey_followups | 1 | 4 | 4 | 1 | 81137 | 77824 | 3313 | 881 | 20.609 | 0.155004 | apply_patch 2, read 1, run 1 |
| 6.7 | interrupted | valkey_followups | 1 | 2 | 2 | 0 | 43523 | 42752 | 771 | 356 | 8.684 | 0.068262 | apply_patch 1, run 1 |
| 6.8 | interrupted | valkey_followups | 1 | 2 | 2 | 0 | 45894 | 44288 | 1606 | 832 | 16.469 | 0.101948 | apply_patch 1, run 1 |
| partial.1 | interrupted | valkey_followups | 0 | 4 | 8 | 5 | 41966 | 33152 | 8814 | 759 | 20.388 | 0.159242 | grep 2, find 1, run 2, read 2, apply_patch 1 |
| partial.2 | interrupted | valkey_followups | 0 | 4 | 6 | 3 | 56217 | 43904 | 12313 | 1492 | 30.489 | 0.241634 | grep 3, apply_patch 1, run 2 |
