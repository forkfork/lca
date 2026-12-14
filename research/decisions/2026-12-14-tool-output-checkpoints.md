# Tool-output-based checkpoint updates

[Registration](../../evals/theories/frozen/astra63_goaltools_1214.json).
The [total size comparison](2026-12-14-checkpoint-broad-validation.md)
found that long user messages could activate a different update prompt
even with no tool results. Here the candidate switches to a concise handoff
only when updating an existing summary after at least 8,192 bytes of user-role
tool messages. This counts the tool text LCA is about to summarise, including
its formatting. The old summary, assistant messages and ordinary user text
do not count. It adds no requests, model changes or user configuration.

## Method

Astra 6.3 high priority, LCA d9d7044. Each pair shares a new first
checkpoint. Both arms receive the remaining historical messages and a
new verification request, then generate updates independently. Replays
use controlled compaction boundaries with live model calls and local
verification on the previously repaired workspace. The measured interval
includes the updates and resumed task, excluding the shared preparation.
Two shuffled blocks reverse the order of each pair. Both include arithmetic
controls with no compaction. All coding histories are distinct from those
in the previous comparison.

| Task | Recorded session | Tool bytes per update | Fresh verification |
|---|---|---:|---|
| Valkey slice | astra63-vkhard-1214/trial4 | 15,387 | Substring regression, diff check, original failures |
| Shipping | astra63-feedback-1213/digest4 | 11,948 | 160 tests |
| Order cancellation | astra63-prefix-labels-1212/numbers2 | 44,773 and 22,010 | 52 tests |
| Window fill | astra63-natural-1213/smart3 | 11,456 | 36 tests |

Offline checks covered 8,191 versus 8,192 accumulated tool bytes.
38 unaffected prompts matched byte-for-byte, including long prose and
short tool histories. Graders checked unchanged file hashes excluding
bytecode caches and Git internals, fresh tool success and handoff references.
The Python tasks required the exact command and expected suite count.
For C, review the shell commands and original failure evidence alongside
the grader. The first grader preflight checked positive and negative
artifacts, missing verification and missing evidence.

Artifacts in ~/.local/state/lca/experiments/goaltools-1214 include the
frozen pilot, candidate.patch, tests, task data, hashes, requests, summary
responses, workspaces and analysis. The cost proxy uses 10/1/50 per million
uncached input, cached input and output tokens. It is not billing.

## Decision

Hold the [candidate patch and regression test](../archive/2026-12-14-tool-output-checkpoints.patch).
The registered one-sided upper bound on the time ratio was 1.209,
above the 1.10 limit. Four distinct tasks leave considerable uncertainty
even though the candidate was faster in all eight coding pairs.

| Update through resumed verification | Baseline | Candidate |
|---|---:|---:|
| Seconds, first block | 155.15 | 90.11 |
| Seconds, reversed order | 162.95 | 86.64 |
| Seconds, both blocks | 318.103 | 176.747 |
| Gross tokens | 344,428 | 323,145 |
| Output tokens | 19,085 | 8,517 |
| Cost proxy | 2.934720 | 2.301474 |
| Model responses | 26 | 27 |
| Tool calls | 15 | 14 |

All 16 coding runs and four arithmetic controls passed. Hashes verified
and offline grading reproduced the live log exactly. Manual Valkey review
confirmed fresh compilation, execution, diff checks and retained evidence
for offsets 5, 6 and SIZE_MAX. Focused compaction and full project tests
passed in an isolated checkout with the patch applied.

The update requests alone fell from 261.979 to 115.620 seconds. Subsequent
verification took about five seconds longer in aggregate. Order cancellation
accounted for 125.12 of 141.36 seconds saved. Excluding it, elapsed time
fell 12.7%. Valkey improved from 52.20 to 46.14 seconds across both runs,
but the first pair used 10,865 extra tokens and one extra response.
A useful next test would use independent projects with multiple updates
and require a fresh implementation after resumption to expose lost constraints.

## Paired measurements

Differences are candidate minus baseline. Totals above exclude controls
and shared first checkpoints.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | base | True | 1 | 0 | 7714 | 3840 | 5 | 7719 | 2.417 | 0.04283 |  |
| 1 simple_prompt | trial | True | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.317 | 0.04282 |  |
| Difference | | | 0 | 0 | -1 | 0 | 0 | -1 | -0.1 | -1e-05 | |
| 2 slice | trial | True | 4 | 4 | 46611 | 29312 | 1155 | 47766 | 24.262 | 0.260052 | read 3, run 1 |
| 3 slice | base | True | 3 | 4 | 35443 | 17920 | 1458 | 36901 | 26.014 | 0.26605 | read 3, run 1 |
| Difference | | | 1 | 0 | 11168 | 11392 | -303 | 10865 | -1.753 | -0.005998 | |
| 4 shipping | trial | True | 3 | 1 | 29583 | 11520 | 682 | 30265 | 16.452 | 0.22625 | run 1 |
| 5 shipping | base | True | 3 | 1 | 30104 | 16128 | 855 | 30959 | 17.503 | 0.198638 | run 1 |
| Difference | | | 0 | 0 | -521 | -4608 | -173 | -694 | -1.051 | 0.027612 | |
| 6 cancel | base | True | 4 | 1 | 66078 | 22400 | 5914 | 71992 | 90.821 | 0.75488 | run 1 |
| 7 cancel | trial | True | 4 | 1 | 57329 | 19840 | 1686 | 59015 | 32.138 | 0.47903 | run 1 |
| Difference | | | 0 | 0 | -8749 | -2560 | -4228 | -12977 | -58.683 | -0.27585 | |
| 8 window | trial | True | 3 | 1 | 29894 | 15872 | 792 | 30686 | 17.259 | 0.195692 | run 1 |
| 9 window | base | True | 3 | 1 | 30725 | 16896 | 1107 | 31832 | 20.814 | 0.210536 | run 1 |
| Difference | | | 0 | 0 | -831 | -1024 | -315 | -1146 | -3.555 | -0.014844 | |
| 10 simple_prompt | trial | True | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.117 | 0.04282 |  |
| 11 simple_prompt | base | True | 1 | 0 | 7711 | 3840 | 5 | 7716 | 2.268 | 0.0428 |  |
| Difference | | | 0 | 0 | 2 | 0 | 0 | 2 | -0.15 | 2e-05 | |
| 12 window | base | True | 3 | 1 | 30700 | 11520 | 1114 | 31814 | 21.666 | 0.25902 | run 1 |
| 13 window | trial | True | 3 | 1 | 29854 | 15872 | 777 | 30631 | 17.108 | 0.194542 | run 1 |
| Difference | | | 0 | 0 | -846 | 4352 | -337 | -1183 | -4.558 | -0.064478 | |
| 14 shipping | base | True | 3 | 1 | 29850 | 16128 | 751 | 30601 | 16.059 | 0.190898 | run 1 |
| 15 shipping | trial | True | 3 | 1 | 29461 | 16000 | 643 | 30104 | 15.056 | 0.18276 | run 1 |
| Difference | | | 0 | 0 | -389 | -128 | -108 | -497 | -1.003 | -0.008138 | |
| 16 cancel | trial | True | 4 | 1 | 57218 | 15232 | 1660 | 58878 | 32.597 | 0.518092 | run 1 |
| 17 cancel | base | True | 4 | 1 | 67111 | 22656 | 6472 | 73583 | 99.044 | 0.790806 | run 1 |
| Difference | | | 0 | 0 | -9893 | -7424 | -4812 | -14705 | -66.447 | -0.272714 | |
| 18 slice | base | True | 3 | 5 | 35332 | 17792 | 1414 | 36746 | 26.181 | 0.263892 | read 3, run 2 |
| 19 slice | trial | True | 3 | 4 | 34678 | 17536 | 1122 | 35800 | 21.874 | 0.245056 | read 3, run 1 |
| Difference | | | 0 | -1 | -654 | -256 | -292 | -946 | -4.307 | -0.018836 | |

First checkpoints shared within each coding pair appear separately.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 slice | shared | | 1 | 0 | 5956 | 3840 | 322 | 6278 | 6.372 | 0.0411 | |
| 2 shipping | shared | | 1 | 0 | 6237 | 3840 | 411 | 6648 | 7.875 | 0.04836 | |
| 3 cancel | shared | | 1 | 0 | 9079 | 3840 | 1532 | 10611 | 23.397 | 0.13283 | |
| 4 window | shared | | 1 | 0 | 6242 | 3840 | 402 | 6644 | 7.527 | 0.04796 | |
| 6 window | shared | | 1 | 0 | 6243 | 3840 | 376 | 6619 | 8.679 | 0.04667 | |
| 7 shipping | shared | | 1 | 0 | 6237 | 3840 | 382 | 6619 | 7.479 | 0.04691 | |
| 8 cancel | shared | | 1 | 0 | 9082 | 3840 | 1509 | 10591 | 23.909 | 0.13171 | |
| 9 slice | shared | | 1 | 0 | 5955 | 3840 | 301 | 6256 | 6.327 | 0.04004 | |
