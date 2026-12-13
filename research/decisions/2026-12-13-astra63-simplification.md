# Simplifying Astra 6.3 guidance on Valkey

## Decision

**Drop the discretionary update rewrite.** Removing the requirement to narrate consecutive investigation batches cut intermediate text updates from eight to two across the coding pair. Generated tokens rose from 3,472 to 3,772 (+8.6%) against a target of at least 10% savings. Model calls rose from 14 to 16, tools from 22 to 24, elapsed time from 73.29 to 84.48 seconds and estimated cost from $0.60055 to $0.65191. Both simplified runs reread regression.c. Neither control did. Both simplified runs made three patches each versus two for each control. This sample cannot attribute individual tool choices to the wording.

**Drop the relaxed citation rewrite.** Tools fell from 24 to 23 (-4.2%), short of the 10% target. Reads fell from five to four, but grounded5 also inspected regression.c via shell head. Both arms used 14 model calls. Generated tokens rose from 3,978 to 4,669 (+17.4%), time from 80.80 to 92.82 seconds and proxy cost from $0.61786 to $0.67443. The two model calls saved on sdstrim offset two extra on memtoull.

All 12 runs passed independent grading and regrading, including four simple controls. All eight coding runs compiled and exercised regression.c and ran git diff --check. External grading checked scope, hidden C cases, success on the fix and failure against the original. No transport or protocol failures. Total proxy $2.71 including controls. Both grounded4 and grounded5 hit an actual linker failure at 1:4 involving _serverAssert before repairing the standalone test. Expected regression failures and recovery costs are included.

**Follow-up observation.** Five of eight create_file patches for regression.c began with a space before the first #include. All five later edited that file and removed the space. None of the other three edited it again. Some patches also made substantive changes. The association does not establish that whitespace caused retries. Inspect first-line generation and test a simpler creation interface before considering automatic rewriting. Leading whitespace can be meaningful.

## Method

Two independently randomized, serial screens with fresh controls, one run per cell, Astra 6.3 high priority with high reasoning. Fixed the current checkout in external source trees and used Valkey 8522802f Git fixtures. The source observation was the preceding Valkey study's vk3 transcript, with intermediate text at 1:1, 2, 3 and 5 and a read at 1:4 of a test created at 1:3. Neither observation alone establishes wasted work.

Each intervention changed only the indicated instruction in system_prompt.lua. The updates arm replaced both update directives with a single instruction to share significant findings or changes of direction. The grounded arm replaced mandatory verbatim tool-result support with an evidence and accurate quotation requirement. The proxy uses $10/$1/$50 per million uncached input, cached input and generated tokens. Actual billing is unknown. Input includes cached tokens. Updates count nonfinal model responses with nonempty text. Differences subtract each screen's own control.

Frozen inputs, runners, manifests with tree hashes, raw requests and responses, transcripts, workspaces and independent regrades are under ~/.local/state/lca/experiments/astra63-simplify-1213/. Cell names identify directories. Grader preflight checked right and wrong arithmetic, unchanged Valkey and known fixes with regression tests. Mock and live request checks covered prompt activation, developer placement and model settings. Short tasks with explicit compile commands cannot assess long-horizon autonomy, citation reliability on research tasks or subjective preference for quieter output.


## Updates screen

[Registration](../../evals/theories/frozen/astra63_updates_1213.json)

| Task | Cell | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Updates | Reads | Tool breakdown |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| simple_prompt | updates0 (base) | 1 | 0 | 7614 | 3840 | 5 | 1.853 | 0.04183 | 0 | 0 |  |
| simple_prompt | updates1 (updates) | 1 | 0 | 7375 | 3840 | 5 | 2.495 | 0.03944 | 0 | 0 |  |
| | Difference | 0 | 0 | -239 | 0 | 0 | 0.642 | -0.00239 | 0 | 0 | |
| valkey_util | updates3 (base) | 7 | 11 | 88717 | 77056 | 1690 | 35.262 | 0.27817 | 4 | 2 | apply_patch 2, find 1, grep 3, read 2, run 3 |
| valkey_util | updates2 (updates) | 7 | 11 | 83044 | 72320 | 1797 | 38.412 | 0.26941 | 1 | 2 | apply_patch 3, find 1, grep 2, read 2, run 3 |
| | Difference | 0 | 0 | -5673 | -4736 | 107 | 3.150 | -0.00876 | -3 | 0 | |
| valkey_sds | updates4 (base) | 7 | 11 | 105696 | 91520 | 1782 | 38.028 | 0.32238 | 4 | 3 | apply_patch 2, find 1, grep 2, read 3, run 3 |
| valkey_sds | updates5 (updates) | 9 | 13 | 144381 | 128896 | 1975 | 46.069 | 0.38250 | 1 | 4 | apply_patch 3, find 1, grep 2, read 4, run 3 |
| | Difference | 2 | 2 | 38685 | 37376 | 193 | 8.041 | 0.06012 | -3 | 1 | |

## Grounded screen

[Registration](../../evals/theories/frozen/astra63_grounded_1213.json)

| Task | Cell | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Updates | Reads | Tool breakdown |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| simple_prompt | grounded1 (base) | 1 | 0 | 7615 | 3840 | 5 | 1.773 | 0.04184 | 0 | 0 |  |
| simple_prompt | grounded0 (grounded) | 1 | 0 | 7539 | 3840 | 5 | 2.135 | 0.04108 | 0 | 0 |  |
| | Difference | 0 | 0 | -76 | 0 | 0 | 0.362 | -0.00076 | 0 | 0 | |
| valkey_util | grounded2 (base) | 5 | 10 | 59374 | 48640 | 1705 | 33.184 | 0.24123 | 4 | 2 | apply_patch 2, grep 3, read 2, run 3 |
| valkey_util | grounded3 (grounded) | 7 | 10 | 85445 | 73088 | 1927 | 40.183 | 0.29301 | 6 | 2 | apply_patch 3, grep 2, read 2, run 3 |
| | Difference | 2 | 0 | 26071 | 24448 | 222 | 6.999 | 0.05178 | 2 | 0 | |
| valkey_sds | grounded4 (base) | 9 | 14 | 132512 | 118016 | 2273 | 47.616 | 0.37663 | 5 | 3 | apply_patch 3, find 1, grep 3, read 3, run 4 |
| valkey_sds | grounded5 (grounded) | 7 | 13 | 105072 | 89600 | 2742 | 52.635 | 0.38142 | 6 | 2 | apply_patch 4, find 1, grep 3, read 2, run 3 |
| | Difference | -2 | -1 | -27440 | -28416 | 469 | 5.019 | 0.00479 | 1 | -1 | |
