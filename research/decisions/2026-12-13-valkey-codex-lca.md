# Valkey on GPT-6.3 Astra High · Codex CLI and LCA

## Six repetitions per task and harness

All 24 coding runs and 12 arithmetic controls passed. The [second extension](../../evals/theories/frozen/astra63_vkengines_n6_1213.json) added two more repetitions per task and harness. It retained the original frozen Lua, eval and native trees, CLI launcher hash and version. Each block ran fresh sessions serially with reversed arm order in the next block. The two new repetitions alone used 19 LCA responses versus 27 for Codex and 235,919 versus 571,031 gross tokens. Both measures stayed lower for LCA in each task family when pooled across six repetitions.

**Consistency across 12 matched pairs.** Each percentage compares LCA with Codex in the same task and repetition. Negative values mean LCA used less. The median gives each pair equal weight. The last column recomputes the ratio of totals 12 times, excluding a different pair each time. It measures sensitivity to a single run pair, not uncertainty across new tasks. The second table gives medians with observed minima and maxima.

| Metric | LCA lower / tied / higher | Median paired change | Paired range | Pooled change omitting one pair |
|---|---:|---:|---:|---:|
| Total tokens | 12 / 0 / 0 | -52.8% | -71.8% to -26.2% | -57.1% to -52.8% |
| Uncached input | 7 / 0 / 5 | -12.5% | -57.5% to +36.6% | -23.3% to -12.1% |
| Model responses | 10 / 1 / 1 | -28.6% | -50.0% to +20.0% | -28.7% to -23.4% |
| Elapsed time | 8 / 0 / 4 | -5.5% | -25.2% to +35.3% | -9.8% to -3.7% |
| Cost proxy | 11 / 0 / 1 | -24.8% | -50.7% to +2.5% | -31.9% to -25.4% |

| Task | Engine | Responses | Total tokens | Elapsed seconds |
|---|---|---:|---:|---:|
| memtoull | Codex | 6.0 (5–7) | 116,151.0 (99,139–125,126) | 32.2 (30.8–35.7) |
| memtoull | LCA | 5.0 (4–6) | 59,662.0 (47,453–73,178) | 33.6 (28.7–36.1) |
| sdstrim | Codex | 8.0 (7–10) | 177,992.5 (138,117–234,104) | 41.9 (38.5–50.8) |
| sdstrim | LCA | 5.0 (4–8) | 65,907.0 (50,685–116,861) | 34.8 (31.9–54.8) |

LCA saved a median of two responses and 1.75 seconds per pair. It used more individual tool calls in ten pairs and tied in two. On the fifth memtoull attempt, Codex used five responses and LCA six. LCA edited two files together, then verified in a separate round. It still used 26.2% fewer gross tokens but took 5.3 seconds longer. This reversal illustrates why tokens, model responses and elapsed time are reported separately.

Across the complete sample LCA used 939,392 fewer cached input tokens and 33,671 fewer uncached input tokens. At the illustrative rates in Accounting, these save about $0.94 and $0.34 respectively. The extra 678 output tokens cost about $0.03. Using unrounded amounts gives a net estimated saving of $1.24 (28.9%). The measured elapsed advantage was 26.254 seconds across all 12 tasks, with Codex slightly faster on memtoull in aggregate. The cost and timing differences varied more than gross token savings. No claim about other projects follows from these repetitions.

| Sample | Engine | Responses | Tools | Input | Cached | Uncached | Output | Gross | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Reps 1–2 | Codex | 31 | 27 | 659,889 | 595,200 | 64,689 | 6,886 | 666,775 | 165.592 | 1.586390 |
| Reps 1–2 | LCA | 21 | 36 | 260,531 | 214,912 | 45,619 | 6,944 | 267,475 | 146.797 | 1.018302 |
| Reps 3–4 | Codex | 27 | 23 | 533,788 | 493,056 | 40,732 | 6,393 | 540,181 | 141.760 | 1.220026 |
| Reps 3–4 | LCA | 23 | 33 | 294,899 | 245,888 | 49,011 | 7,309 | 302,208 | 148.051 | 1.101448 |
| Reps 5–6 | Codex | 27 | 23 | 564,196 | 499,200 | 64,996 | 6,835 | 571,031 | 146.753 | 1.490910 |
| Reps 5–6 | LCA | 19 | 29 | 229,380 | 187,264 | 42,116 | 6,539 | 235,919 | 133.003 | 0.935374 |
| All memtoull | Codex | 36 | 30 | 683,152 | 610,688 | 72,464 | 8,778 | 691,930 | 195.455 | 1.774228 |
| All memtoull | LCA | 30 | 44 | 351,565 | 288,640 | 62,925 | 9,576 | 361,141 | 198.469 | 1.396690 |
| All sdstrim | Codex | 49 | 43 | 1,074,721 | 976,768 | 97,953 | 11,336 | 1,086,057 | 258.650 | 2.523098 |
| All sdstrim | LCA | 33 | 54 | 433,245 | 359,424 | 73,821 | 11,216 | 444,461 | 229.382 | 1.658434 |
| Pooled | Codex | 85 | 73 | 1,757,873 | 1,587,456 | 170,417 | 20,114 | 1,777,987 | 454.105 | 4.297326 |
| Pooled | LCA | 63 | 98 | 784,810 | 648,064 | 136,746 | 20,792 | 805,602 | 427.851 | 3.055124 |

Each response count below is for one coding run. Each row pairs the same task and repetition. Time is in seconds.

| Task | Rep | Codex responses | LCA responses | Codex gross | LCA gross | Codex time | LCA time |
|---|---:|---:|---:|---:|---:|---:|---:|
| sdstrim | 1 | 10 | 6 | 234,104 | 80,940 | 50.827 | 40.753 |
| sdstrim | 2 | 8 | 5 | 184,565 | 67,211 | 45.593 | 36.783 |
| sdstrim | 3 | 8 | 8 | 173,286 | 116,861 | 40.529 | 54.838 |
| sdstrim | 4 | 7 | 5 | 138,117 | 64,161 | 38.547 | 31.917 |
| sdstrim | 5 | 8 | 5 | 176,546 | 64,603 | 39.974 | 32.774 |
| sdstrim | 6 | 8 | 4 | 179,439 | 50,685 | 43.180 | 32.317 |
| memtoull | 1 | 7 | 5 | 125,126 | 60,281 | 35.673 | 34.682 |
| memtoull | 2 | 6 | 5 | 122,980 | 59,043 | 33.499 | 34.579 |
| memtoull | 3 | 6 | 5 | 112,383 | 63,769 | 31.139 | 28.651 |
| memtoull | 4 | 6 | 5 | 116,395 | 57,417 | 31.545 | 32.645 |
| memtoull | 5 | 5 | 6 | 99,139 | 73,178 | 30.790 | 36.113 |
| memtoull | 6 | 6 | 4 | 115,907 | 47,453 | 32.809 | 31.799 |

## Earlier checkpoint at four repetitions per task and harness

**Both engines passed all eight coding runs each.** LCA used fewer gross tokens in all eight matched pairs and fewer model responses in seven, with one tie. Across both tasks that is 52.8% fewer gross tokens and 24.1% fewer model responses. Model-issued tools rose 38.0%, uncached input fell 10.2%, output rose 7.3% and the cost proxy fell 24.5%. The [README](../../README.md#how-lca-used-fewer-model-turns-than-codex-on-valkey) summarizes the pooled results.

The [registered extension](../../evals/theories/frozen/astra63_vkengines_n4_1213.json) added two fresh matched pairs per task after the original two. The frozen Lua, eval tree including fixtures, native modules, CLI launcher hash and CLI version matched the original manifest. We used the same prompts and graders, ran serially, and reversed arm order in the second new block. All eight arithmetic controls across the two studies passed and are excluded below. The following tables separate the extension from the original sample and show the individual pairs.

| Sample | Engine | Responses | Tools | Input | Cached | Uncached | Output | Gross | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Original | Codex | 31 | 27 | 659,889 | 595,200 | 64,689 | 6,886 | 666,775 | 165.592 | 1.586390 |
| Original | LCA | 21 | 36 | 260,531 | 214,912 | 45,619 | 6,944 | 267,475 | 146.797 | 1.018302 |
| Extension | Codex | 27 | 23 | 533,788 | 493,056 | 40,732 | 6,393 | 540,181 | 141.760 | 1.220026 |
| Extension | LCA | 23 | 33 | 294,899 | 245,888 | 49,011 | 7,309 | 302,208 | 148.051 | 1.101448 |
| All memtoull | Codex | 25 | 21 | 471,021 | 431,488 | 39,533 | 5,863 | 476,884 | 131.856 | 1.119968 |
| All memtoull | LCA | 20 | 30 | 234,421 | 191,488 | 42,933 | 6,089 | 240,510 | 130.557 | 0.925268 |
| All sdstrim | Codex | 33 | 29 | 722,656 | 656,768 | 65,888 | 7,416 | 730,072 | 175.496 | 1.686448 |
| All sdstrim | LCA | 24 | 39 | 321,009 | 269,312 | 51,697 | 8,164 | 329,173 | 164.291 | 1.194482 |
| Pooled | Codex | 58 | 50 | 1,193,677 | 1,088,256 | 105,421 | 13,279 | 1,206,956 | 307.352 | 2.806416 |
| Pooled | LCA | 44 | 69 | 555,430 | 460,800 | 94,630 | 14,253 | 569,683 | 294.848 | 2.119750 |

Each response count below is for one coding run. Each row pairs the same task and repetition. Time is in seconds.

| Task | Rep | Codex responses | LCA responses | Codex gross | LCA gross | Codex time | LCA time |
|---|---:|---:|---:|---:|---:|---:|---:|
| sdstrim | 1 | 10 | 6 | 234,104 | 80,940 | 50.827 | 40.753 |
| sdstrim | 2 | 8 | 5 | 184,565 | 67,211 | 45.593 | 36.783 |
| sdstrim | 3 | 8 | 8 | 173,286 | 116,861 | 40.529 | 54.838 |
| sdstrim | 4 | 7 | 5 | 138,117 | 64,161 | 38.547 | 31.917 |
| memtoull | 1 | 7 | 5 | 125,126 | 60,281 | 35.673 | 34.682 |
| memtoull | 2 | 6 | 5 | 122,980 | 59,043 | 33.499 | 34.579 |
| memtoull | 3 | 6 | 5 | 112,383 | 63,769 | 31.139 | 28.651 |
| memtoull | 4 | 6 | 5 | 116,395 | 57,417 | 31.545 | 32.645 |

The extension alone confirmed the response and gross-token direction (14.8% and 44.1% lower for LCA). Uncached input rose 20.3% and elapsed time rose 4.4% in those new runs. In sdstrim repetition three, LCA recovered from a regression-test linker failure and corrected a misplaced comment. Both needed eight responses, and Codex finished 14.3 seconds earlier. LCA was faster in five of eight pairs, for 4.1% less pooled elapsed time. The direction of the timing difference varied between blocks. Repetition improves the view of variability on these two fixes without increasing the number of distinct tasks.

## Original results (repetitions 1–2)

All eight coding runs and all four controls passed. Both task families used fewer model responses and gross tokens with LCA. Each row below sums two independent attempts per engine, excluding arithmetic.

| Task | Engine | Responses | Model-issued tools | Gross tokens | Uncached input | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|
| memtoull | Codex | 13 | 11 | 248,106 | 20,046 | 69.172 | 0.577284 |
| memtoull | LCA | 10 | 17 | 119,324 | 21,324 | 69.261 | 0.459416 |
| sdstrim | Codex | 18 | 16 | 418,669 | 44,643 | 96.420 | 1.009106 |
| sdstrim | LCA | 11 | 19 | 148,151 | 24,295 | 77.536 | 0.558886 |

Overall, LCA used 32.3% fewer model responses and 59.9% fewer gross tokens. It issued more individual tool calls (36 vs 27). Cached input accounted for 90.2% of Codex input and 82.5% of LCA input. Uncached input fell 29.5% and output rose 0.8%. The cost proxy fell 35.8% (1.586390 → 1.018302) and elapsed time fell 11.4% (165.592s → 146.797s). We would investigate whether combining checks with edits helps on more complex tasks before drawing broader conclusions.

## Setup

The [registered comparison](../../evals/theories/frozen/astra63_vkengines_1213.json) compares full harnesses. [LCA 4c177b0](https://github.com/forkfork/lca/tree/4c177b0) and Codex CLI 0.177.3 each got fresh copies of [Valkey 8522802](https://github.com/valkey-io/valkey/tree/8522802fe32a9b92231c3a1dbf1592aa5722c753), the same task prompt and repository guidance, and one user request per session. We checked model and high reasoning in LCA provider requests and Codex turn metadata. Both requested priority. Codex does not expose the served tier in this capture. The eval adapter kept CLI session logs for accounting. No LCA verification command was preset.

The two blocks ran serially with arm order reversed. Each started with a paired arithmetic control. The coding tasks were deliberately narrow:

- **memtoull** in src/util.c must reject missing digits and suffix multiplication overflow while preserving valid zero, leading zeros, case handling, optional error reporting and the full unsigned range.
- **sdstrim** in src/sds.c must preserve embedded zero bytes at either end of binary strings. Trimming must remain in place and maintain length and termination.

Each agent had to add a standalone regression.c, compile and run it against the target source with GCC and section garbage collection, and check whitespace with `git diff --check`. The external grader compares files and executable bits to the original, runs hidden C cases, checks the submitted regression against the modified source and requires it to compile and fail against the original. Each grade is repeated on a separate copy. Before live runs the graders rejected unchanged code and accepted reference solutions. The first reference copies had different AGENTS.md files, which the scope check correctly rejected. Preflight was repeated with just the two permitted files transferred to clean fixtures.

No full server build, integration testing or upstream changes. This is a comparison of focused C repairs. Two repetitions of two tasks cannot establish a general ranking.

## Where the model responses went

In the first memtoull pair, both engines wrote a test that exposed the bug before changing the implementation. Codex rejected missing digits immediately after scanning them. LCA added the condition at an existing digit-count guard. Both guarded multiplication with an unsigned maximum divided by the multiplier.

| Model response | Codex CLI (cell 2) | LCA (cell 3) |
|---|---|---|
| 1 | Inspect working tree and locate source | Batch two searches, file discovery and a shell check |
| 2 | Read code and project guidance | Read two source slices together |
| 3 | Add regression | Add regression and run it against the original |
| 4 | Compile and demonstrate failure | Patch the function, rerun regression and check whitespace |
| 5 | Patch the function | Report result |
| 6 | Compile, rerun and inspect the diff | |
| 7 | Report result | |

LCA's [patch schema](../../lua/agent/tool_registry.lua) accepts a model-supplied check. The [execution loop](../../lua/agent/core.lua) runs it after eligible successful mutations and appends the observed result to the patch response. This preserves a decision point after failure. The model can diagnose the failure before editing again. Codex used separate calls for patching and checking in this example. Its general code execution tool can also batch operations. The trace describes the choices made in this run.

The first pair's successive input counts were 14,495 / 15,099 / 17,596 / 18,323 / 18,899 / 19,331 / 19,806 for Codex and 9,232 / 10,656 / 12,060 / 13,256 / 13,615 for LCA. A smaller first request and fewer subsequent requests both mattered. Codex reused 115,456 cached tokens versus 48,000 for LCA, so Codex actually used **less uncached input** in that pair (8,093 vs 10,819). Elapsed time differed by only 0.991s despite the large gross-token gap.

The reversed memtoull pair is a useful counterexample. Codex bundled the source patch and final verification into one `exec` on response five (cell 9) and finished in six responses. LCA again took five. Over both memtoull pairs, LCA used 119,324 gross tokens against 248,106 for Codex, yet the summed times were almost identical (69.261s and 69.172s).

The first sdstrim pair included extra work on both sides. Codex checked more source and repeated the failing test while refining the regression. LCA's first test failed to link. It fixed the test, saw the expected behavior failure and then patched the implementation. Those retries count in full. The comparison does not isolate the effect of the patch tool, source formatting or system prompt. The [separate line-number experiment](2026-12-13-astra63-nolabels.md) compares two versions of LCA while holding the other variables fixed.

The second sdstrim LCA run (cell 10) took another route. It issued both patches in one response, then compared the new test on original and patched source in a single shell command. Codex (cell 11) verified the fix, refined it and verified again. Each of the eight coding trajectories included compilation, a demonstration of the original failure and a successful check of the fix. Independent whitespace checks passed on every returned workspace.

## Accounting

A model response is one recorded provider request for LCA or one increase in cumulative token usage in a fresh Codex session. We reconciled Codex totals against the CLI usage report. The CLI count is a proxy because we do not see its raw network requests. A response can issue several calls. Tool counts here use model-issued calls, including the Codex `exec` wrapper and LCA's individual native tools. Neither nested operations inside an `exec` nor checks attached to LCA patches count as additional model-issued calls. Counts of these different primitives are not directly comparable as amounts of work.

Gross tokens sum input (including cache hits) and output over all responses. Uncached input subtracts cache reads. The proxy uses weights of 10 per million uncached input, 1 per million cached input and 50 per million output tokens. It is an illustrative calculation, not measured billing. Seconds are summed engine times, excluding independent grading. Change rows are LCA minus Codex. The four arithmetic controls are listed separately from the coding totals.

The local archive is `~/.local/state/lca/experiments/astra63-vkengines-1213/`. It includes the manifest, study.py, report.py, actions.py, frozen engine and fixtures, task prompts, per-cell workspaces, Codex rollouts, LCA requests, grades and independent regrades. Raw transcripts remain local.


During the run a status inspection refreshed the stat cache of the SDS fixture's Git index. This changed the first post-run tree digest. Comparing the index entries showed identical paths, modes, stages and object IDs. The refreshed copy is preserved as index-refreshed. Restoring only the initial index bytes from the fixture archive reproduced the registered digest. All twelve cells passed the subsequent audit. No workspace content, outcomes or grader inputs were rewritten.

## Original cell ledger

| Cell | Task | Engine | Grade | Responses | Tools | Input | Cached | Uncached | Output | Gross | Seconds | Proxy | Tool calls |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | codex | True | 1 | 0 | 13462 | 10752 | 2710 | 5 | 13467 | 5.379 | 0.038102 |  |
| 1 | simple_prompt | lca | True | 1 | 0 | 7706 | 3840 | 3866 | 5 | 7711 | 2.967 | 0.04275 |  |
| | Change | | | 0 | 0 | -5756 | -6912 | 1156 | 0 | -5756 | -2.412 | 0.004648 | |
| 2 | valkey_util | codex | True | 7 | 6 | 123549 | 115456 | 8093 | 1577 | 125126 | 35.673 | 0.275236 | exec 6 |
| 3 | valkey_util | lca | True | 5 | 8 | 58819 | 48000 | 10819 | 1462 | 60281 | 34.682 | 0.22929 | grep 2, find 1, run 1, read 2, apply_patch 2 |
| | Change | | | -2 | 2 | -64730 | -67456 | 2726 | -115 | -64845 | -0.991 | -0.045946 | |
| 4 | valkey_sds | codex | True | 10 | 9 | 232061 | 203392 | 28669 | 2043 | 234104 | 50.827 | 0.592232 | exec 9 |
| 5 | valkey_sds | lca | True | 6 | 10 | 78878 | 66688 | 12190 | 2062 | 80940 | 40.753 | 0.291688 | grep 2, find 1, run 1, read 3, apply_patch 3 |
| | Change | | | -4 | 1 | -153183 | -136704 | -16479 | 19 | -153164 | -10.074 | -0.300544 | |
| 6 | simple_prompt | lca | True | 1 | 0 | 7705 | 3840 | 3865 | 5 | 7710 | 1.877 | 0.04274 |  |
| 7 | simple_prompt | codex | True | 1 | 0 | 13462 | 10752 | 2710 | 5 | 13467 | 5.436 | 0.038102 |  |
| | Change | | | 0 | 0 | -5757 | -6912 | 1155 | 0 | -5757 | -3.559 | 0.004638 | |
| 8 | valkey_util | lca | True | 5 | 9 | 57481 | 46976 | 10505 | 1562 | 59043 | 34.579 | 0.230126 | grep 3, find 1, run 1, read 2, apply_patch 2 |
| 9 | valkey_util | codex | True | 6 | 5 | 121521 | 109568 | 11953 | 1459 | 122980 | 33.499 | 0.302048 | exec 5 |
| | Change | | | -1 | 4 | -64040 | -62592 | -1448 | 103 | -63937 | 1.08 | -0.071922 | |
| 10 | valkey_sds | lca | True | 5 | 9 | 65353 | 53248 | 12105 | 1858 | 67211 | 36.783 | 0.267198 | grep 3, run 2, read 2, apply_patch 2 |
| 11 | valkey_sds | codex | True | 8 | 7 | 182758 | 166784 | 15974 | 1807 | 184565 | 45.593 | 0.416874 | exec 7 |
| | Change | | | -3 | 2 | -117405 | -113536 | -3869 | 51 | -117354 | -8.81 | -0.149676 | |

## Extension cell ledger (repetitions 3–4)

The extension uses its own cell numbers and runs sdstrim first. Earlier cell references in the walkthrough refer to the original ledger. The new archive is `~/.local/state/lca/experiments/astra63-vkengines-n4-1213/`. It contains the frozen inputs, raw sessions, model and tool audits, separate workspace regrades, and pool.py and summarize.py for pooling with the original archive. The model and usage audit passed on all twelve extension cells. Each coding workspace also passed an independent whitespace check.

| Cell | Task | Engine | Grade | Responses | Tools | Input | Cached | Uncached | Output | Gross | Seconds | Proxy | Tool calls |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | lca | True | 1 | 0 | 7705 | 3840 | 3865 | 5 | 7710 | 2.538 | 0.04274 |  |
| 1 | simple_prompt | codex | True | 1 | 0 | 13462 | 10752 | 2710 | 5 | 13467 | 5.866 | 0.038102 |  |
| | Change | | | 0 | 0 | -5757 | -6912 | 1155 | 0 | -5757 | -3.328 | 0.004638 | |
| 2 | valkey_sds | lca | True | 8 | 12 | 114241 | 98304 | 15937 | 2620 | 116861 | 54.838 | 0.388674 | grep 2, find 1, run 1, read 4, apply_patch 4 |
| 3 | valkey_sds | codex | True | 8 | 7 | 171441 | 158592 | 12849 | 1845 | 173286 | 40.529 | 0.379332 | exec 7 |
| | Change | | | 0 | 5 | -57200 | -60288 | 3088 | 775 | -56425 | 14.309 | 0.009342 | |
| 4 | valkey_util | lca | True | 5 | 6 | 62373 | 51328 | 11045 | 1396 | 63769 | 28.651 | 0.231578 | grep 1, run 1, read 2, apply_patch 2 |
| 5 | valkey_util | codex | True | 6 | 5 | 110977 | 101504 | 9473 | 1406 | 112383 | 31.139 | 0.266534 | exec 5 |
| | Change | | | -1 | 1 | -48604 | -50176 | 1572 | -10 | -48614 | -2.488 | -0.034956 | |
| 6 | simple_prompt | codex | True | 1 | 0 | 13464 | 10752 | 2712 | 5 | 13469 | 5.185 | 0.038122 |  |
| 7 | simple_prompt | lca | True | 1 | 0 | 7704 | 3840 | 3864 | 5 | 7709 | 2.282 | 0.04273 |  |
| | Change | | | 0 | 0 | -5760 | -6912 | 1152 | 0 | -5760 | -2.903 | 0.004608 | |
| 8 | valkey_sds | codex | True | 7 | 6 | 136396 | 128000 | 8396 | 1721 | 138117 | 38.547 | 0.29801 | exec 6 |
| 9 | valkey_sds | lca | True | 5 | 8 | 62537 | 51072 | 11465 | 1624 | 64161 | 31.917 | 0.246922 | grep 2, run 1, read 3, apply_patch 2 |
| | Change | | | -2 | 2 | -73859 | -76928 | 3069 | -97 | -73956 | -6.63 | -0.051088 | |
| 10 | valkey_util | codex | True | 6 | 5 | 114974 | 104960 | 10014 | 1421 | 116395 | 31.545 | 0.27615 | exec 5 |
| 11 | valkey_util | lca | True | 5 | 7 | 55748 | 45184 | 10564 | 1669 | 57417 | 32.645 | 0.234274 | grep 3, run 1, read 1, apply_patch 2 |
| | Change | | | -1 | 2 | -59226 | -59776 | 550 | 248 | -58978 | 1.1 | -0.041876 | |


## Extension cell ledger (repetitions 5–6)

The second extension has independent cell numbers. Its local archive is `~/.local/state/lca/experiments/astra63-vkengines-n6-1213/`. It includes study.py, the frozen manifest and fixtures, per-cell logs and regrades, actions.py for verification review, report.py for the cell ledger, and pool.py, summarize.py and spread.py for the three-study analysis. The original and modified fixture checks, model and usage audit, post-edit verification and independent whitespace checks passed. Controls are excluded from all coding comparisons.

| Cell | Task | Engine | Grade | Responses | Tools | Input | Cached | Uncached | Output | Gross | Seconds | Proxy | Tool calls |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | lca | True | 1 | 0 | 7705 | 3840 | 3865 | 5 | 7710 | 1.973 | 0.04274 |  |
| 1 | simple_prompt | codex | True | 1 | 0 | 13464 | 10752 | 2712 | 5 | 13469 | 5.175 | 0.038122 |  |
| | Change | | | 0 | 0 | -5759 | -6912 | 1153 | 0 | -5759 | -3.202 | 0.004618 | |
| 2 | valkey_sds | lca | True | 5 | 8 | 63040 | 51840 | 11200 | 1563 | 64603 | 32.774 | 0.24199 | grep 3, run 1, read 2, apply_patch 2 |
| 3 | valkey_sds | codex | True | 8 | 7 | 174659 | 157184 | 17475 | 1887 | 176546 | 39.974 | 0.426284 | exec 7 |
| | Change | | | -3 | 1 | -111619 | -105344 | -6275 | -324 | -111943 | -7.2 | -0.184294 | |
| 4 | valkey_util | lca | True | 6 | 9 | 71340 | 60800 | 10540 | 1838 | 73178 | 36.113 | 0.2581 | grep 2, run 2, read 2, apply_patch 3 |
| 5 | valkey_util | codex | True | 5 | 4 | 97736 | 75648 | 22088 | 1403 | 99139 | 30.79 | 0.366678 | exec 4 |
| | Change | | | 1 | 5 | -26396 | -14848 | -11548 | 435 | -25961 | 5.323 | -0.108578 | |
| 6 | simple_prompt | codex | True | 1 | 0 | 13466 | 10752 | 2714 | 5 | 13471 | 5.217 | 0.038142 |  |
| 7 | simple_prompt | lca | True | 1 | 0 | 7708 | 3840 | 3868 | 12 | 7720 | 2.153 | 0.04312 |  |
| | Change | | | 0 | 0 | -5758 | -6912 | 1154 | 7 | -5751 | -3.064 | 0.004978 | |
| 8 | valkey_sds | codex | True | 8 | 7 | 177406 | 162816 | 14590 | 2033 | 179439 | 43.18 | 0.410366 | exec 7 |
| 9 | valkey_sds | lca | True | 4 | 7 | 49196 | 38272 | 10924 | 1489 | 50685 | 32.317 | 0.221962 | grep 2, find 1, run 1, read 1, apply_patch 2 |
| | Change | | | -4 | 0 | -128210 | -124544 | -3666 | -544 | -128754 | -10.863 | -0.188404 | |
| 10 | valkey_util | codex | True | 6 | 5 | 114395 | 103552 | 10843 | 1512 | 115907 | 32.809 | 0.287582 | exec 5 |
| 11 | valkey_util | lca | True | 4 | 5 | 45804 | 36352 | 9452 | 1649 | 47453 | 31.799 | 0.213322 | run 2, find 1, apply_patch 2 |
| | Change | | | -2 | 0 | -68591 | -67200 | -1391 | 137 | -68454 | -1.01 | -0.07426 | |
