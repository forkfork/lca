# Astra 6.3 editing, planning and cache reuse

These paired screens follow the [engine comparison](2026-12-12-astra63-engines.md) and [first follow-ups](2026-12-12-astra63-followups.md). We changed one interface or policy per comparison, leaving the production defaults alone. Each task has one sample per arm. Read the per-task comparisons within each screen. The baselines are fresh samples and vary considerably.

## Keep contextual patches

The two observed Codex CLI 0.177.3 runs on this machine used freeform `tools.apply_patch` through the code execution tool. Cancellation grouped 4, 3, 2 and 1 files. The discount run grouped 3. All thirteen file updates replayed through LCA's current Lua contextual diff parser and produced byte-identical files. This establishes compatibility with the observed hunks. LCA exposes a JSON function for one file per call. The CLI's ability to group files is a separate question.

The [tagged edit comparison](../../evals/theories/frozen/astra63_edit_1212_v2.json) restored the edit implementation from d3ad7656, its tool instructions, tagged grep header and descending same-file execution on the current engine. Both arms showed the same line tags. No multi_edit. The controls preserved the same checkout changes to job handling. The archived 15 edit and 21 parallel tests passed after using the current job receipt assertion for one outdated job test. A real three-hunk policy patch and three tagged edits both passed the reference grader. No-op and broken variants failed.

The [first registration](../../evals/theories/frozen/astra63_edit_1212.json) halted after the tagged arithmetic control. The outgoing description called the labels stale-edit tags, whereas the checker expected display tags. The task passed but activation failed. That attempt, edit0, used one response, no tools, 7,573 input including 3,840 cached, 13 output, 1.93 seconds and $0.04182 proxy. The new registration checked the correct description and started from scratch.

Across the coding tasks, tagged edits needed 18 mutation calls versus 11 patches. Both used 12 model responses. Tagged output rose by 163 tokens (4,093 to 4,256) against a 10% reduction gate. Total input plus output increased by 36,892 tokens. Tagged edits were 1.61 seconds faster in aggregate. On the small policy task, three tagged replacements used fewer argument bytes than one patch (433 versus 578), yet model output still increased by 53 tokens. On cancellation, tagged read 380 more source lines, including 325 lines of tests. This limits attribution of the gross difference to editing syntax.

| Task | Arm | Rounds | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Math | Tagged | 1 | 0 | 7,574 | 3,840 | 12 | 7,586 | — | — | 1.98 | 0.0418 |
| Math | Baseline | 1 | 0 | 7,611 | 3,840 | 5 | 7,616 | — | — | 3.23 | 0.0418 |
| Policy | Tagged | 5 | 9 | 43,949 | 24,960 | 562 | 44,511 | 15,214 | 58.1% | 15.84 | 0.2429 |
| Policy | Baseline | 5 | 6 | 42,550 | 23,936 | 509 | 43,059 | 14,804 | 57.6% | 16.65 | 0.2355 |
| Cancellation | Baseline | 7 | 27 | 118,407 | 79,488 | 3,584 | 121,991 | 35,057 | 68.3% | 65.85 | 0.6479 |
| Cancellation | Tagged | 7 | 37 | 153,737 | 106,240 | 3,694 | 157,431 | 43,671 | 70.1% | 65.05 | 0.7659 |

- editv2 (Policy, Tagged) — edit 3, find 2, grep 1, read 2, run 1
- editv3 (Policy, Baseline) — apply_patch 1, find 2, grep 1, read 1, run 1
- editv4 (Cancellation, Baseline) — apply_patch 10, find 2, read 13, run 1, update_plan 1
- editv5 (Cancellation, Tagged) — edit 15, find 2, read 18, run 1, update_plan 1

## Drop the line-label change under the registered rule

The [line label trial](../../evals/theories/frozen/astra63_numbers_1212.json) removed four-character hashes from read and grep, preserving line numbers and the contextual patch tool. Tool guidance reflected the new labels. Cumulative coding input fell 17.9% from 198,496 to 163,060 and elapsed time fell 4.68 seconds. Model rounds increased from 11 to 12, missing the gate. On cancellation, all 787 lines read with short labels also appeared in the tagged run, saving 3,935 bytes on matched lines. The tagged run additionally read 369 test lines and had an abrupt cache drop. On discount the short-label run read 46 additional test lines. These are read-tool counts, excluding grep. Neither the full gross reduction nor the cache change can be attributed solely to tags. In particular, the shared grep header still mentioned display tags in the experimental arm.

| Task | Arm | Rounds | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Math | Baseline | 1 | 0 | 7,613 | 3,840 | 13 | 7,626 | — | — | 2.02 | 0.0422 |
| Math | Numbers | 1 | 0 | 7,601 | 3,840 | 13 | 7,614 | — | — | 4.43 | 0.0421 |
| Cancellation | Baseline | 7 | 31 | 159,079 | 93,184 | 3,896 | 162,975 | 62,030 | 59.0% | 75.27 | 0.9469 |
| Cancellation | Numbers | 8 | 28 | 125,727 | 85,760 | 3,635 | 129,362 | 36,113 | 69.4% | 70.49 | 0.6672 |
| Discount | Baseline | 4 | 7 | 39,417 | 22,656 | 973 | 40,390 | 12,946 | 59.2% | 23.72 | 0.2389 |
| Discount | Numbers | 4 | 8 | 37,333 | 21,248 | 1,004 | 38,337 | 12,278 | 58.6% | 23.81 | 0.2323 |

- numbers2 (Cancellation, Baseline) — apply_patch 10, find 2, read 17, run 1, update_plan 1
- numbers3 (Cancellation, Numbers) — apply_patch 10, find 2, read 14, run 1, update_plan 1
- numbers4 (Discount, Baseline) — apply_patch 3, grep 2, read 1, run 1
- numbers5 (Discount, Numbers) — apply_patch 3, find 1, grep 1, read 2, run 1

## Advance the cache experiment to fresh validation

The [developer input screen](../../evals/theories/frozen/astra63_prefix_1212.json) kept the opening paragraph in the instructions field and put the remaining unchanged guidance at the front of the input as a developer message. Every request was checked by reconstructing the original text. This changes message placement and potentially instruction handling. No fixture included project instruction files. Never infer equivalence on untrusted repositories or resumptions from this test.

Follow-up uncached input decreased 57.1% from 55,760 to 23,935. Total coding input rose by 2,999 tokens, model rounds remained 12, output increased by 306 and elapsed time rose 9.5% from 93.75 to 102.67 seconds. Legacy proxy cost dropped from $0.986 to $0.718. Discount used the same tool counts in both arms and the baseline's final cache count fell from 6,144 to 3,840. On cancellation the last request reused 24,960 of 26,696 input tokens versus 22,016 of 25,943. Every captured request transition retained a stable parsed prefix. No backend cause is established.

| Task | Arm | Rounds | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Math | Baseline | 1 | 0 | 7,609 | 3,840 | 13 | 7,622 | — | — | 2.64 | 0.0422 |
| Math | Developer | 1 | 0 | 7,614 | 3,840 | 5 | 7,619 | — | — | 2.48 | 0.0418 |
| Discount | Baseline | 4 | 9 | 39,507 | 17,664 | 952 | 40,459 | 18,027 | 43.4% | 20.15 | 0.2837 |
| Discount | Developer | 4 | 9 | 39,636 | 31,488 | 1,043 | 40,679 | 4,331 | 86.5% | 23.34 | 0.1651 |
| Cancellation | Developer | 8 | 28 | 142,513 | 119,040 | 3,974 | 146,487 | 19,604 | 85.5% | 79.33 | 0.5525 |
| Cancellation | Baseline | 8 | 27 | 139,643 | 98,048 | 3,759 | 143,402 | 37,733 | 71.4% | 73.60 | 0.7019 |

- prefix2 (Discount, Baseline) — apply_patch 3, find 2, grep 1, read 2, run 1
- prefix3 (Discount, Developer) — apply_patch 3, find 2, grep 1, read 2, run 1
- prefix4 (Cancellation, Developer) — apply_patch 10, find 2, read 14, run 1, update_plan 1
- prefix5 (Cancellation, Baseline) — apply_patch 10, find 2, read 13, run 1, update_plan 1

## Planning like the observed Codex runs

The original CLI cancellation rollout listed 17 tools and none was a dedicated planning tool. Its opening named the files and tests to inspect, the change and the verification. Two later messages explained the transaction design and the remaining transport work. The discount run had only an opening plan before its final answer. This describes visible behavior in those runs. We cannot infer private planning or generalize to every Codex interface.

The [commentary trial](../../evals/theories/frozen/astra63_commentary_1212.json) retained the checklist function for explicit requests. For ordinary coding it replaced mandatory investigation updates and automatic planning guidance with a concrete opening plan and progress alongside meaningful actions. Both treatments opened with a task-specific plan and verification. Neither produced a checklist. Cancellation reported the transaction helper and serializer before changing files, then explained receipt replay and announced the test run. Its initial plan included reading supplied tests. Eleven of eighteen requested reads were deferred, so the opening was an intention, not proof those tests had been read. All 52 tests were run successfully.

| Pooled coding output | Current | Commentary | Change |
|---|---:|---:|---:|
| Public updates | 368 | 284 | −84 |
| Checklist calls | 86 | 0 | −86 |
| Edit calls | 2,989 | 3,099 | +110 |
| Other tool calls | 834 | 1,033 | +199 |
| Reasoning | 214 | 404 | +190 |
| Final answers | 207 | 183 | −24 |
| Total | 4,698 | 5,003 | +305 |

**Drop this prompt as an output-saving change.** The planning component saved 170 generated tokens and the number of public updates fell from ten to seven. Across both tasks model rounds fell from 13 to 12 and gross tokens fell from 193,567 to 178,455. Elapsed time increased by 0.79 seconds. The predeclared 5% output reduction failed. The treatment generated more reasoning, editing and other tool tokens. The latter includes requests the executor never ran. A future test could tell the model the read-only limit before dispatch and measure generated requests that were discarded. The earlier higher-cap experiment addressed a different mechanism.

| Task | Arm | Rounds | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Math | Baseline | 1 | 0 | 7,611 | 3,840 | 5 | 7,616 | — | — | 2.48 | 0.0418 |
| Math | Commentary | 1 | 0 | 7,360 | 3,840 | 13 | 7,373 | — | — | 2.35 | 0.0397 |
| Cancellation | Baseline | 8 | 27 | 139,550 | 98,048 | 3,593 | 143,143 | 37,637 | 71.5% | 66.65 | 0.6927 |
| Cancellation | Commentary | 7 | 27 | 125,381 | 82,304 | 3,965 | 129,346 | 39,464 | 66.5% | 70.27 | 0.7113 |
| Discount | Baseline | 5 | 11 | 49,319 | 29,696 | 1,105 | 50,424 | 15,812 | 62.0% | 25.99 | 0.2812 |
| Discount | Commentary | 5 | 11 | 48,071 | 29,696 | 1,038 | 49,109 | 14,810 | 63.6% | 23.16 | 0.2653 |

- commentary2 (Cancellation, Baseline) — apply_patch 10, find 2, read 13, run 1, update_plan 1
- commentary3 (Cancellation, Commentary) — apply_patch 10, find 2, grep 1, read 13, run 1
- commentary4 (Discount, Baseline) — apply_patch 3, find 2, read 5, run 1
- commentary5 (Discount, Commentary) — apply_patch 3, find 2, read 5, run 1

## Keep the single-file patch interface

The [grouped patch screen](../../evals/theories/frozen/astra63_bundle_1212.json) wrapped existing-file updates in Codex-style Begin/End Patch text within LCA's ordinary function. This exercises multi-file packaging without assuming endpoint support for new native tool types. The fixture-only prototype validates every section before writing, keeps read/write conflict checks and uses the same Lua hunk parser. It does not offer transactional rollback after an I/O failure. Negative checks rejected traversal, duplicate paths and unsupported deletions without changes. The unmodified single-file tool independently replayed the successful edits.

The grouped run used just four patch calls versus fourteen attempts across both tasks. The discount update grouped three files, and cancellation used groups of four, seven and one file, revisiting models and migrations. The baseline discount run tried reading and patching pricing.py together. The harness blocked the change at bundle3 call 2, and call 3 completed it after inspection. This failed attempt remains counted.

**Drop grouping as a round-saving measure.** Total tool calls decreased from 39 to 29. Model rounds rose from 13 to 14, gross tokens rose from 196,077 to 216,521 and time changed from 97.67 to 97.28 seconds. Both arms read the same number of lines. A smaller number of mutation receipts did not reduce the number of times the model needed to respond.

| Task | Arm | Rounds | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Math | Grouped | 1 | 0 | 7,589 | 3,840 | 13 | 7,602 | — | — | 4.49 | 0.0420 |
| Math | Baseline | 1 | 0 | 7,611 | 3,840 | 13 | 7,624 | — | — | 1.95 | 0.0422 |
| Discount | Grouped | 5 | 9 | 50,571 | 26,368 | 1,059 | 51,630 | 20,414 | 52.5% | 23.86 | 0.3213 |
| Discount | Baseline | 5 | 12 | 51,523 | 31,360 | 1,144 | 52,667 | 16,349 | 62.7% | 28.40 | 0.2902 |
| Cancellation | Baseline | 8 | 27 | 139,658 | 97,920 | 3,752 | 143,410 | 37,875 | 71.3% | 69.27 | 0.7029 |
| Cancellation | Grouped | 9 | 20 | 160,852 | 116,736 | 4,039 | 164,891 | 40,275 | 73.7% | 73.42 | 0.7598 |

- bundle2 (Discount, Grouped) — apply_patch 1, find 2, grep 1, read 4, run 1
- bundle3 (Discount, Baseline) — apply_patch 4, find 2, grep 1, read 4, run 1. Failed tools included apply_patch
- bundle4 (Cancellation, Baseline) — apply_patch 10, find 2, read 13, run 1, update_plan 1
- bundle5 (Cancellation, Grouped) — apply_patch 3, find 2, read 13, run 1, update_plan 1

## Replication on previously unused tasks

**Advance developer input placement to wider validation.** The [fresh replication](../../evals/theories/frozen/astra63_prefix_replication_1212.json) tested a repeated configuration block and a grep-driven diagnostic fix, using unchanged engines. Post-first uncached input fell 83.5% from 28,697 to 4,746, and total uncached input fell from 36,311 to 12,367. The arms used nine rounds and eleven tools each. Gross tokens changed only from 77,566 to 77,459. Time decreased from 32.26 to 30.46 seconds in aggregate, although the grep task was 1.15 seconds slower. The proxy fell from $0.463 to $0.236. The baseline tried Git status on a fixture without Git metadata (fresh2 call 1), then used file hashes to check scope. Its failed request remains counted. The grep pair had identical tool counts and no failures.

Do not equate better cache reuse with smaller context or guaranteed latency savings. This is promising enough for a validation cohort with project guidance, multiple user turns, resumed sessions and compaction. Test instruction precedence and tool-output isolation as hard gates before use beyond controlled fixtures. The offline review diffs are in the evidence directory as `prefix.patch` and `commentary.patch`. They are separate experiments and have not been tested together.

| Task | Arm | Rounds | Tools | Input | Cached | Output | Total | Later uncached | Later hits | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Math | Developer | 1 | 0 | 7,613 | 3,840 | 5 | 7,618 | — | — | 2.44 | 0.0418 |
| Math | Baseline | 1 | 0 | 7,611 | 3,840 | 12 | 7,623 | — | — | 2.49 | 0.0421 |
| Repeated | Baseline | 5 | 7 | 44,194 | 24,704 | 927 | 45,121 | 15,690 | 57.1% | 21.52 | 0.2660 |
| Repeated | Developer | 5 | 7 | 44,320 | 36,736 | 727 | 45,047 | 3,782 | 89.7% | 18.57 | 0.1489 |
| Grep | Baseline | 4 | 4 | 32,181 | 15,360 | 264 | 32,445 | 13,007 | 47.0% | 10.74 | 0.1968 |
| Grep | Developer | 4 | 4 | 32,175 | 27,392 | 237 | 32,412 | 964 | 96.1% | 11.90 | 0.0871 |

- fresh2 (Repeated, Baseline) — apply_patch 1, find 1, read 2, run 3. Failed tools included run
- fresh3 (Repeated, Developer) — apply_patch 1, find 2, read 2, run 2
- fresh4 (Grep, Baseline) — apply_patch 1, grep 1, read 1, run 1
- fresh5 (Grep, Developer) — apply_patch 1, grep 1, read 1, run 1

## Accounting and reproducibility

Raw evidence and frozen engines are local at `~/.local/state/lca/experiments/astra63-prefix-labels-1212/`. Run the commands below in that directory for cell summaries. The separate Codex rollout evidence is in the sibling `astra63-engines-1212/` directory.

```sh
source env.sh
python3 report.py numbers prefix editv commentary bundle fresh
python3 analyze.py numbers prefix editv commentary bundle fresh
python3 messages.py
python3 match.py
```

Each registration fixes high reasoning, GPT-6.3 Astra, normal context, priority tier, user prompt, fixture, grader, tool contract, random seed, budget and decision rule. The external runner selects frozen Lua trees, so the [registrations](../../evals/theories/frozen/) are excluded from the stock runner. Hashes include the dirty working tree used for the trials. Cells are in launch order. The first two are the arithmetic control. Sequencing is serial with shuffled adjacent pairs. The initial edit setup failure is separately accounted above. Each coding task required externally graded files, final verification and replay of successful mutation calls against a clean fixture. External regrades use new copies and preserve the first grades. The fixed 52-test cancellation contract is visible to the model. This measures implementation and execution on a supplied contract, not unseen-test generalization.

The tables report provider responses as rounds, completed tool operations including errors as tools, and cumulative input plus output as total. Later uncached input and hit rates exclude each first response. The legacy proxy uses $10/$1/$50 per million uncached input, cached input and output, excluding service tier and hosted costs. These are comparative estimates only, not a 6.3 price or subscription bill. Elapsed seconds are agent time including tool execution but excluding external grading. Different generated code, timing and cache state introduce variation. A screen is suitable for rejecting a change or advancing to validation only.

The local catalog for Astra 6.3 identifies freeform patches and code mode. It also advertises reasoning changes and audio input. These entries alone do not establish wire support or equivalent orchestration in LCA. Priorities after these experiments are to expose execution limits before large batches, verify prompt placement across resume, compaction and project instructions, and compare grouped patch failure handling under conflicting edits. Avoid mapping CLI-specific automatic delegation or persistence labels to raw reasoning strings without evidence that the provider accepts them and LCA can fulfill their behavior.

All 36 matched cells passed original grading and independent regrading. The 24 coding workspaces matched replay. All 37 attempts including the initial activation failure reconciled with the [output analyzer](../../evals/analyze_output.py), with no unattributed output tokens. Total legacy proxy including the halted attempt was approximately $10.95. No experimental behavior is enabled in the installed LCA.
