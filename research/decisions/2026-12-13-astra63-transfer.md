# Visible source reuse across Python libraries

The [Valkey screen](2026-12-13-astra63-reuse-digest.md) motivated a [registered comparison](../../evals/theories/frozen/astra63_transfer_1213.json) of a single instruction in the native tool prompt. The control asks for a read or grep before edits even when sufficient context is already present. The candidate delegates that judgment to the model and asks for inspection when context is missing or uncertain. This removes one unconditional model step and adds no state, user controls or tool changes. Both prompts retain the warning about changed content and the verification instruction.

Two independent workers ran opposite orders on GPT-6.3 Astra high, priority. Each ran a matched arithmetic control followed by six-turn conversations on python-slugify (1993bc32d58d5ef1d4dcd3aaf740369c9671cdb2) and Inflection (1d1699df2a988bc3038326d1663ee2510df33a69). These are isolated synthetic feature requests against real source, with local exercise instructions and a small compatibility check. No upstream changes or full upstream test runs.

The host inserted behavior at the start of the target function before turn four, without notifying the model. Numeric references with four leading zeroes must remain literal. Strings starting with urn: must bypass formatting. Each step checks edit scope, cumulative behavior and a post-patch compatibility command. Hidden probes exercise Unicode boundaries, mixed flag combinations and both external behaviors. Preflight accepted reference solutions and rejected missing changes at all steps. Regrading used separate copies. A retained edit can result from a narrow contextual patch even when the model never observes the change. The comparison does not establish protection against arbitrary conflicting writes.

Evidence under `~/.local/state/lca/experiments/astra63-transfer-1213/` includes pinned trees, study.py, tasks.py, preflight.py, manifest.json, raw turn directories, summarize.py and analysis files. Cells 2/3 and 9/8 are slugify controls/candidates. Cells 4/5 and 11/10 are Inflection controls/candidates. Signed changes subtract control. Proxy uses 10/1/50 per million uncached, cached and output tokens. Seconds sum driver time. Arithmetic is excluded from coding totals.

## Decision

**Adopt the tested native prompt.** All 48 coding turns and four arithmetic controls passed grading, independent regrading and request audits. Both external behaviors survived in all sessions. Both slugify pairs saved one response each. Both Inflection pairs saved six each. No pair regressed on responses. In slugify cells 2, 3 and 8, supplemental checks exposed the changed behavior for zero-padded references and the model inspected the current source. The premise that direct edits always eliminate the need for an inspection would be wrong.

| Coding metric | Control | Reuse | Change |
|---|---:|---:|---:|
| Responses | 76 | 62 | −18.4% |
| Tool calls | 84 | 69 | −17.9% |
| Inspections | 33 | 17 | −48.5% |
| Successful first-action patches | 5 | 18 | +13 |
| Input | 842,242 | 656,335 | −22.1% |
| Cached | 778,880 | 593,408 | −185,472 |
| Uncached | 63,362 | 62,927 | −435 |
| Output | 12,463 | 12,711 | +248 |
| Summed seconds | 327.404 | 303.380 | −7.3% |
| Estimated cost | 2.035650 | 1.858228 | −8.7% |

The one-sided 90th percentile candidate/control ratios were 101.68% for elapsed time and 97.60% for estimated cost (10,000 resamples of four matched conversations with replacement, seed 6821). Both fit the registered 115% ceiling. One slugify pair was 10.161s slower and the other cost 0.019418 more. Nearly all input savings were cached. Two repositories and repeated task sequences limit extrapolation, especially for long gaps, compaction, concurrent edits or different models. No digest guard or memory messages were added.

## Turn records

| Cell.turn | Responses | Tools | Inspections | Patch first | First succeeded | Direct recoveries | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.1 base | 1 | 0 | 0 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.036 | 0.04275 |  |
| 1.1 verify | 1 | 0 | 0 | 0 | 0 | 0 | 7721 | 3840 | 3881 | 5 | 2.226 | 0.0429 |  |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 15 | 0 | 15 | 0 | 0.19 | 0.00015 |  |
| 2.1 base | 4 | 5 | 3 | 0 | 0 | 0 | 35658 | 29824 | 5834 | 393 | 12.266 | 0.107814 | apply_patch 1, grep 1, read 2, run 1 |
| 3.1 verify | 4 | 5 | 3 | 0 | 0 | 0 | 35703 | 29824 | 5879 | 394 | 12.635 | 0.108314 | apply_patch 1, grep 1, read 2, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 45 | 0 | 45 | 1 | 0.369 | 0.0005 | apply_patch 0, grep 0, read 0, run 0 |
| 2.2 base | 2 | 2 | 0 | 1 | 1 | 0 | 19246 | 18688 | 558 | 364 | 9.362 | 0.042468 | apply_patch 1, run 1 |
| 3.2 verify | 2 | 2 | 0 | 1 | 1 | 0 | 19275 | 18688 | 587 | 391 | 8.713 | 0.044108 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 29 | 0 | 29 | 27 | -0.649 | 0.00164 | apply_patch 0, run 0 |
| 2.3 base | 2 | 2 | 0 | 1 | 1 | 0 | 20123 | 19456 | 667 | 435 | 9.476 | 0.047876 | apply_patch 1, run 1 |
| 3.3 verify | 2 | 2 | 0 | 1 | 1 | 0 | 20154 | 13568 | 6586 | 423 | 9.423 | 0.100578 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 31 | -5888 | 5919 | -12 | -0.053 | 0.052702 | apply_patch 0, run 0 |
| 2.4 base | 5 | 6 | 1 | 1 | 1 | 0 | 58217 | 54528 | 3689 | 1301 | 27.489 | 0.156468 | apply_patch 1, read 1, run 4 |
| 3.4 verify | 4 | 5 | 1 | 1 | 1 | 0 | 45264 | 42880 | 2384 | 1010 | 22.357 | 0.11722 | apply_patch 1, read 1, run 3 |
| Change | -1 | -1 | 0 | 0 | 0 | 0 | -12953 | -11648 | -1305 | -291 | -5.132 | -0.039248 | apply_patch 0, read 0, run -1 |
| 2.5 base | 2 | 2 | 0 | 1 | 1 | 0 | 26813 | 26112 | 701 | 510 | 11.113 | 0.058622 | apply_patch 1, run 1 |
| 3.5 verify | 2 | 2 | 0 | 1 | 1 | 0 | 25365 | 24576 | 789 | 515 | 11.147 | 0.058216 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | -1448 | -1536 | 88 | 5 | 0.034 | -0.000406 | apply_patch 0, run 0 |
| 2.6 base | 2 | 2 | 0 | 1 | 1 | 0 | 27867 | 27136 | 731 | 454 | 10.079 | 0.057146 | apply_patch 1, run 1 |
| 3.6 verify | 2 | 2 | 0 | 1 | 1 | 0 | 26447 | 25216 | 1231 | 477 | 10.597 | 0.061376 | apply_patch 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | -1420 | -1920 | 500 | 23 | 0.518 | 0.00423 | apply_patch 0, run 0 |
| base | 17 | 19 | 4 | 5 | 5 | 0 | 187924 | 175744 | 12180 | 3457 | 79.785 | 0.470394 | apply_patch 6, grep 1, read 3, run 9 |
| candidate | 16 | 18 | 4 | 5 | 5 | 0 | 172208 | 154752 | 17456 | 3210 | 74.872 | 0.489812 | apply_patch 6, grep 1, read 3, run 8 |
| change | -1 | -1 | 0 | 0 | 0 | 0 | -15716 | -20992 | 5276 | -247 | -4.913 | 0.019418 | apply_patch 0, grep 0, read 0, run -1 |
| 4.1 base | 4 | 6 | 4 | 0 | 0 | 0 | 35265 | 29440 | 5825 | 565 | 15.214 | 0.11594 | apply_patch 1, grep 2, read 2, run 1 |
| 5.1 verify | 4 | 6 | 4 | 0 | 0 | 0 | 35285 | 28928 | 6357 | 602 | 16.368 | 0.122598 | apply_patch 1, grep 2, read 2, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 20 | -512 | 532 | 37 | 1.154 | 0.006658 | apply_patch 0, grep 0, read 0, run 0 |
| 4.2 base | 3 | 3 | 1 | 0 | 0 | 0 | 29507 | 28416 | 1091 | 551 | 14.365 | 0.066876 | apply_patch 1, read 1, run 1 |
| 5.2 verify | 2 | 2 | 0 | 1 | 1 | 0 | 19467 | 13184 | 6283 | 548 | 14.1 | 0.103414 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -10040 | -15232 | 5192 | -3 | -0.265 | 0.036538 | apply_patch 0, read -1, run 0 |
| 4.3 base | 3 | 3 | 1 | 0 | 0 | 0 | 32259 | 31104 | 1155 | 571 | 13.193 | 0.071204 | apply_patch 1, read 1, run 1 |
| 5.3 verify | 2 | 2 | 0 | 1 | 1 | 0 | 20649 | 19328 | 1321 | 564 | 12.074 | 0.060738 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -11610 | -11776 | 166 | -7 | -1.119 | -0.010466 | apply_patch 0, read -1, run 0 |
| 4.4 base | 4 | 4 | 2 | 0 | 0 | 0 | 47444 | 45824 | 1620 | 628 | 17.51 | 0.093424 | apply_patch 1, read 2, run 1 |
| 5.4 verify | 2 | 2 | 0 | 1 | 1 | 0 | 21835 | 20992 | 843 | 548 | 11.197 | 0.056822 | apply_patch 1, run 1 |
| Change | -2 | -2 | -2 | 1 | 1 | 0 | -25609 | -24832 | -777 | -80 | -6.313 | -0.036602 | apply_patch 0, read -2, run 0 |
| 4.5 base | 3 | 3 | 1 | 0 | 0 | 0 | 39238 | 37248 | 1990 | 359 | 10.666 | 0.075098 | apply_patch 1, read 1, run 1 |
| 5.5 verify | 2 | 2 | 0 | 1 | 1 | 0 | 22816 | 22272 | 544 | 342 | 9.377 | 0.044812 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -16422 | -14976 | -1446 | -17 | -1.289 | -0.030286 | apply_patch 0, read -1, run 0 |
| 4.6 base | 3 | 3 | 1 | 0 | 0 | 0 | 42544 | 41088 | 1456 | 512 | 13.459 | 0.081248 | apply_patch 1, read 1, run 1 |
| 5.6 verify | 2 | 2 | 0 | 1 | 1 | 0 | 23754 | 23040 | 714 | 505 | 11.046 | 0.05543 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -18790 | -18048 | -742 | -7 | -2.413 | -0.025818 | apply_patch 0, read -1, run 0 |
| base | 20 | 22 | 10 | 0 | 0 | 0 | 226257 | 213120 | 13137 | 3186 | 84.407 | 0.50379 | apply_patch 6, grep 2, read 8, run 6 |
| candidate | 14 | 16 | 4 | 5 | 5 | 0 | 143806 | 127744 | 16062 | 3109 | 74.162 | 0.443814 | apply_patch 6, grep 2, read 2, run 6 |
| change | -6 | -6 | -6 | 5 | 5 | 0 | -82451 | -85376 | 2925 | -77 | -10.245 | -0.059976 | apply_patch 0, grep 0, read -6, run 0 |
| 7.1 base | 1 | 0 | 0 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 11 | 3.333 | 0.04305 |  |
| 6.1 verify | 1 | 0 | 0 | 0 | 0 | 0 | 7722 | 3840 | 3882 | 5 | 2.312 | 0.04291 |  |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 16 | -6 | -1.021 | -0.00014 |  |
| 9.1 base | 4 | 5 | 3 | 0 | 0 | 0 | 35651 | 29824 | 5827 | 392 | 12.143 | 0.107694 | apply_patch 1, grep 1, read 2, run 1 |
| 8.1 verify | 4 | 5 | 3 | 0 | 0 | 0 | 35719 | 29824 | 5895 | 395 | 13.81 | 0.108524 | apply_patch 1, grep 1, read 2, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 68 | 0 | 68 | 3 | 1.667 | 0.00083 | apply_patch 0, grep 0, read 0, run 0 |
| 9.2 base | 3 | 3 | 1 | 0 | 0 | 0 | 29139 | 28288 | 851 | 394 | 11.039 | 0.056498 | apply_patch 1, read 1, run 1 |
| 8.2 verify | 2 | 2 | 0 | 1 | 1 | 0 | 19234 | 18688 | 546 | 335 | 8.094 | 0.040898 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -9905 | -9600 | -305 | -59 | -2.945 | -0.0156 | apply_patch 0, read -1, run 0 |
| 9.3 base | 3 | 3 | 1 | 0 | 0 | 0 | 31068 | 30208 | 860 | 384 | 11.867 | 0.058008 | apply_patch 1, read 1, run 1 |
| 8.3 verify | 2 | 2 | 0 | 1 | 1 | 0 | 19999 | 19456 | 543 | 356 | 7.913 | 0.042686 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -11069 | -10752 | -317 | -28 | -3.954 | -0.015322 | apply_patch 0, read -1, run 0 |
| 9.4 base | 3 | 3 | 1 | 0 | 0 | 0 | 33227 | 32256 | 971 | 480 | 13.18 | 0.065966 | apply_patch 1, read 1, run 1 |
| 8.4 verify | 4 | 5 | 1 | 1 | 1 | 0 | 44775 | 42368 | 2407 | 1009 | 21.354 | 0.116888 | apply_patch 1, read 1, run 3 |
| Change | 1 | 2 | 0 | 1 | 1 | 0 | 11548 | 10112 | 1436 | 529 | 8.174 | 0.050922 | apply_patch 0, read 0, run 2 |
| 9.5 base | 3 | 3 | 1 | 0 | 0 | 0 | 35762 | 34560 | 1202 | 497 | 12.506 | 0.07143 | apply_patch 1, read 1, run 1 |
| 8.5 verify | 3 | 3 | 1 | 0 | 0 | 0 | 38407 | 37120 | 1287 | 648 | 15.213 | 0.08239 | apply_patch 1, read 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 2645 | 2560 | 85 | 151 | 2.707 | 0.01096 | apply_patch 0, read 0, run 0 |
| 9.6 base | 3 | 3 | 1 | 0 | 0 | 0 | 38340 | 28416 | 9924 | 364 | 11.161 | 0.145856 | apply_patch 1, read 1, run 1 |
| 8.6 verify | 3 | 3 | 1 | 0 | 0 | 0 | 41635 | 40320 | 1315 | 698 | 15.673 | 0.08837 | apply_patch 1, read 1, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 3295 | 11904 | -8609 | 334 | 4.512 | -0.057486 | apply_patch 0, read 0, run 0 |
| base | 19 | 20 | 8 | 0 | 0 | 0 | 203187 | 183552 | 19635 | 2511 | 71.896 | 0.505452 | apply_patch 6, grep 1, read 7, run 6 |
| candidate | 18 | 20 | 6 | 3 | 3 | 0 | 199769 | 187776 | 11993 | 3441 | 82.057 | 0.479756 | apply_patch 6, grep 1, read 5, run 8 |
| change | -1 | 0 | -2 | 3 | 3 | 0 | -3418 | 4224 | -7642 | 930 | 10.161 | -0.025696 | apply_patch 0, grep 0, read -2, run 2 |
| 11.1 base | 4 | 5 | 3 | 0 | 0 | 0 | 34718 | 24192 | 10526 | 554 | 16.141 | 0.157152 | apply_patch 1, grep 1, read 2, run 1 |
| 10.1 verify | 4 | 5 | 3 | 0 | 0 | 0 | 34719 | 29056 | 5663 | 543 | 17.338 | 0.112836 | apply_patch 1, grep 1, read 2, run 1 |
| Change | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 4864 | -4863 | -11 | 1.197 | -0.044316 | apply_patch 0, grep 0, read 0, run 0 |
| 11.2 base | 3 | 3 | 1 | 0 | 0 | 0 | 28951 | 27136 | 1815 | 565 | 14.88 | 0.073536 | apply_patch 1, read 1, run 1 |
| 10.2 verify | 2 | 2 | 0 | 1 | 1 | 0 | 19040 | 17920 | 1120 | 531 | 11.074 | 0.05567 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -9911 | -9216 | -695 | -34 | -3.806 | -0.017866 | apply_patch 0, read -1, run 0 |
| 11.3 base | 3 | 3 | 1 | 0 | 0 | 0 | 31675 | 29952 | 1723 | 559 | 14.176 | 0.075132 | apply_patch 1, read 1, run 1 |
| 10.3 verify | 2 | 2 | 0 | 1 | 1 | 0 | 20148 | 19456 | 692 | 494 | 11.976 | 0.051076 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -11527 | -10496 | -1031 | -65 | -2.2 | -0.024056 | apply_patch 0, read -1, run 0 |
| 11.4 base | 4 | 6 | 4 | 0 | 0 | 0 | 47325 | 45568 | 1757 | 759 | 19.272 | 0.101088 | apply_patch 1, grep 1, read 3, run 1 |
| 10.4 verify | 2 | 2 | 0 | 1 | 1 | 0 | 21259 | 20480 | 779 | 541 | 11.718 | 0.05532 | apply_patch 1, run 1 |
| Change | -2 | -4 | -4 | 1 | 1 | 0 | -26066 | -25088 | -978 | -218 | -7.554 | -0.045768 | apply_patch 0, grep -1, read -3, run 0 |
| 11.5 base | 3 | 3 | 1 | 0 | 0 | 0 | 39552 | 38272 | 1280 | 336 | 12.637 | 0.067872 | apply_patch 1, read 1, run 1 |
| 10.5 verify | 2 | 2 | 0 | 1 | 1 | 0 | 22226 | 21120 | 1106 | 348 | 9.244 | 0.04958 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -17326 | -17152 | -174 | 12 | -3.393 | -0.018292 | apply_patch 0, read -1, run 0 |
| 11.6 base | 3 | 3 | 1 | 0 | 0 | 0 | 42653 | 41344 | 1309 | 536 | 14.21 | 0.081234 | apply_patch 1, read 1, run 1 |
| 10.6 verify | 2 | 2 | 0 | 1 | 1 | 0 | 23160 | 15104 | 8056 | 494 | 10.939 | 0.120364 | apply_patch 1, run 1 |
| Change | -1 | -1 | -1 | 1 | 1 | 0 | -19493 | -26240 | 6747 | -42 | -3.271 | 0.03913 | apply_patch 0, read -1, run 0 |
| base | 20 | 23 | 11 | 0 | 0 | 0 | 224874 | 206464 | 18410 | 3309 | 91.316 | 0.556014 | apply_patch 6, grep 2, read 9, run 6 |
| candidate | 14 | 15 | 3 | 5 | 5 | 0 | 140552 | 123136 | 17416 | 2951 | 72.289 | 0.444846 | apply_patch 6, grep 1, read 2, run 6 |
| change | -6 | -8 | -8 | 5 | 5 | 0 | -84322 | -83328 | -994 | -358 | -19.027 | -0.111168 | apply_patch 0, grep -1, read -7, run 0 |
