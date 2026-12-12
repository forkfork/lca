# Valkey on Astra 6.3

**Advance to opt-in use and broader validation.** The [registered screen](../../evals/theories/frozen/astra63_valkey_1212.json) cleared all thresholds. Leave the default alone. A frozen local copy is available via `lca-astra-trial`. It shares ordinary LCA credentials and state and does not track checkout changes.

Across coding tasks, uncached input after the first response dropped 75.2% (minimum 20%). Follow-up hit rate rose on both tasks. Responses tied at 14. Elapsed time fell 5.7% and the cost proxy fell 42.5% (maximum regression 15% each). Total tokens fell only 1.1%, while tools increased from 20 to 23. The main benefit is cache reuse.

Both arms used gpt-6.3-astra, high reasoning and priority service. The candidate keeps the opening paragraph in instructions and sends the remaining text as the first developer message on regular requests. We checked exact reassembly, Valkey instructions, roles, tier, model and usage on every call. All six runs passed initial and independent grading.

## Results

Later hits are percentages of input after the first call, with changes in percentage points. Control has no later calls. Time includes tools and excludes external grading. Proxy uses legacy $10/$1/$50 per million uncached, cached and output tokens, excluding priority and hosted costs. The six attempts totaled $1.7404 on that proxy. Actual billing is unknown.

| Task | Placement | Responses | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Control | Current | 1 | 0 | 7,609 | 3,840 | 5 | 7,614 | — | — | 2.630 | 0.0418 |
| Control | Developer | 1 | 0 | 7,616 | 3,840 | 5 | 7,621 | — | — | 2.377 | 0.0418 |
|  | Change | +0 | +0 | +7 | +0 | +0 | +7 | +0 | +0.00 | -0.253 | +0.0001 |
| memtoull | Current | 6 | 7 | 68,877 | 38,656 | 1,916 | 70,793 | 24,919 | 58.28 | 37.758 | 0.4367 |
| memtoull | Developer | 7 | 11 | 86,816 | 73,600 | 1,706 | 88,522 | 7,907 | 89.82 | 37.813 | 0.2911 |
|  | Change | +1 | +4 | +17,939 | +34,944 | -210 | +17,729 | -17,012 | +31.54 | +0.055 | -0.1456 |
| sdstrim | Current | 8 | 13 | 115,067 | 71,808 | 2,223 | 117,290 | 37,947 | 64.17 | 48.079 | 0.6155 |
| sdstrim | Developer | 7 | 12 | 95,441 | 82,432 | 2,019 | 97,460 | 7,699 | 91.08 | 43.090 | 0.3135 |
|  | Change | -1 | -1 | -19,626 | +10,624 | -204 | -19,830 | -30,248 | +26.91 | -4.989 | -0.3021 |

## Verification and interpretation

Each coding cell started from an isolated Git copy of [Valkey 8522802f](https://github.com/valkey-io/valkey/tree/8522802fe32a9b92231c3a1dbf1592aa5722c753). Each changed one C file and added a standalone regression.c. We compiled each regression against patched and original source, required success and failure respectively, checked independent C cases, verified scope and checked git diff --check. We tested the graders against original, corrected and out-of-scope workspaces. These focused checks omit the full Valkey build and integration suite.

- For memtoull both implementations rejected missing digits and guarded multiplication while preserving valid unsigned boundaries. Current used 3 shell calls, 3 patches and 1 grep. Developer used 3 shell calls, 3 patches, 3 greps and 2 reads.
- For sdstrim both used an exclusive end pointer and explicit NUL checks. Current used 3 shell calls, 3 patches, 3 greps and 4 reads. Developer used 3 shell calls, 3 patches, 2 greps and 4 reads.
- Both developer runs tested before fixing the source. Their failed tests at call 1:4 demonstrated the original bugs. Current batched before/after checks using Git. Its sdstrim test initially failed to link at 1:4 and added an assertion handler before succeeding. Verification order and test design can affect response counts independently of prompt placement.

One pair per task leaves substantial uncertainty. Randomization with seed 6329 put current first in all pairs, so order effects remain possible. Next use counterbalanced repetitions on longer multi-file tasks before considering a default change.

Local evidence at ~/.local/state/lca/experiments/astra63-valkey-1212 includes manifest.json, hashes, study.py, frozen source and fixtures, guidance.patch, and vk0 through vk5 in table order. Run python3 stats.py there to inspect totals. The trial is separate from the frozen evidence.

## Subsequent rollout

After reviewing the results, the user explicitly chose to move to the improved version. The normal Codex path now uses the tested placement for GPT-6.3 Astra. Other models and compaction requests keep their existing layout. This was a user-directed rollout. The screen remains limited to two coding pairs.
