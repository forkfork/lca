# Astra 6.3 engine screen, 12 December 2026

**Drop the hypothesis that separate LCA reads and edits increase both model rounds and gross tokens on both tasks.** Keep current defaults. Investigate cache reuse first. One run per cell cannot establish a general advantage.

[Registration](../../evals/theories/astra63_engines.json) used seed 6312, high reasoning and identical user prompts within each pair. Evidence lives in ~/.local/state/lca/experiments/astra63-engines-1212/ including frozen source, manifest, screen.py, hashes, original grades, workspaces, requests and responses for LCA, and CLI JSONL plus persistent rollouts for Codex 0.177.3. Run python3 report.py there to inspect rounds. Used run_once directly because the campaign controller lacks this cross-engine activation and pricing contract. Only the frozen CLI driver omitted --ephemeral to retain rollout evidence. Grader preflight covered known good and bad examples. The originating turn was 5 in lca-20260929-143242-695796-2071076a.log.jsonl, where calls 2–3 retried a rejected patch.

## Results

Each run had one user turn. Rounds count model responses including the final answer. LCA requests were checked for model and effort. Codex uses rollout turn context and distinct increasing cumulative usage records reconciled to CLI totals, since the driver hardcodes one turn. Codex wire payloads were unavailable. Gross includes cache hits once plus output.

| Cell and task | Engine | Rounds | Tools completed | Input | Cached | Uncached | Output | Gross | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 arithmetic | LCA | 1 | 0 | 7611 | 3840 | 3771 | 5 | 7616 | 2.89 | .0418 |
| 1 arithmetic | Codex | 1 | 0 | 13466 | 10752 | 2714 | 5 | 13471 | 5.57 | .0381 |
| 2 cancellation | LCA | 8 | 28 | 137617 | 95232 | 42385 | 3701 | 141318 | 70.97 | .7041 |
| 3 cancellation | Codex | 14 | 10 | 417054 | 381056 | 35998 | 4094 | 421148 | 114.50 | .9457 |
| 4 discount | LCA | 5 | 12 | 49863 | 25600 | 24263 | 1099 | 50962 | 25.09 | .3232 |
| 5 discount | Codex | 5 | 4 | 75888 | 70528 | 5360 | 923 | 76811 | 31.79 | .1703 |

LCA minus Codex for arithmetic, cancellation and discount respectively was −5855 / −279830 / −25849 gross tokens, 0 / −6 / 0 rounds, +1057 / +6387 / +18903 uncached input and −2.68 / −43.53 / −6.70 seconds. Total proxy $2.2233 uses legacy GPT-6 rates, excludes tier and hosted tool charges and is not a 6.3 price or invoice. LCA requested priority and Codex configuration specified default. Cache warmth and service routing were uncontrolled. Timing includes CLI startup and excludes grading.

All six independent grades passed. Both engines ran 52 cancellation tests and five checkout tests after editing. Both also checked discount boundaries in the test command. **Cancellation has a protocol caveat.** Its README restricts shell use to unittest. Codex used shell inspection including grep after a Node read was denied noninteractive approval. The grader accepts the artifact and verification but misses this restriction. Treat this pair as descriptive only. Codex's initial compound inspection returned nonzero on both tasks. The cancellation workspace had no Git metadata. No patch retries were needed.

## What actually happened

- Cancellation LCA completed 13 reads, two finds, one grep, one plan, ten patches and one test invocation. Round 3 requested nine reads, seven ran, and round 5 included both deferred paths along with other work. Two groups of five patches sufficed. Codex used 13 outer exec calls including two tool lookups and the denied read. CLI events captured six commands and four patches covering ten files. A broad source dump was truncated. Codex read more tests and reviewed edited source. LCA relied more on README and targeted implementation reads.
- Discount followed the same five rounds in each engine. Both inspected twice, edited, verified and answered. LCA used six reads, two finds, three patches and one run. Codex used three shell commands and one multi-file patch across four exec calls, also hashing protected files. Reducing operations alone would save no demonstrated model round.

## Next changes to test separately

1. Add a per-request cache diagnostic to the trace inspector. Compare actual serialized prefix stability, tool and instruction attribution, previous input size, cached tokens, connection reuse and tier. In cell 4 only input changed in parsed bodies and previous items remained a prefix. Hits fell from 8064 to 3840 on the final call despite 11105 prior input tokens. Codex hit 16256 of 16805 final input. Stable parsed bodies cannot prove stable server cache placement. First reproduce with matched tiers and separate cold and warm starts. Investigate stable tool serialization and volatile instructions only where measurements show divergence. Preserve the existing cache key boundary.
2. Test a concrete plan-plus-inspection example in the update_plan description. Cell 2 round 2 used 10899 input and 137 output for planning alone before independent reads. The general prompt already discourages this. Measure standalone plan frequency and elapsed time while retaining plans, correctness and verification. Do not credit the full round as savings before replication.
3. Expose the seven-read cap to the model and compare with the existing ten-read option on fresh broad tasks. Track requested, executed and deferred calls separately. Round 5 had other necessary reads, so this trace does not establish an avoidable round. Keep batching and targeted reads.
4. For replication, use engine-neutral inspection rules, track actual Codex responses and outer tools in the driver, match service tiers and randomize order across repeats. Require artifact and protocol success together before interpreting efficiency.
