# Valkey on GPT-6.3 Astra High · Codex CLI and LCA

## Results

All eight coding runs and all four controls passed. Both task families used fewer model responses and gross tokens with LCA. The [README](../../README.md#how-lca-used-fewer-model-turns-than-codex-on-valkey) summarizes the comparison. Each row below sums two independent attempts per engine, excluding arithmetic.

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

## Cell ledger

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
