# Astra 6.3 cache, planning and read limits, 12 December 2026

Three small paired screens followed the [engine comparison](2026-12-12-astra63-engines.md). Each changed one factor within LCA. The original signals were the drop to 3,840 cached tokens in cell 4 call 5, a standalone plan in cell 2 call 2 and nine requested reads with seven executed in the next call. Use the latest LCA checkout's `scripts/inspect-trace.py --cache` on each cell's `transcript.log.jsonl` to inspect these signals.

## Decisions

**Drop the service-tier change.** The [cache registration](../../evals/theories/frozen/astra63_cache_1212.json) required 20% less uncached input after the first call. Switching from priority to default reduced it from 17,895 to 16,423 (8.2%). Follow-up cache hits rose from 57.0% to 62.0%, but coding time increased from 21.90 to 32.88 seconds, above the 20% tolerance. Total tokens increased by 1,601 and both runs took five responses. Each arm ran the five supplied tests plus boundary checks. Priority used five reads, two finds, three patches and one run. Default used four reads and one grep in place of five reads.

In both runs the first two requests hit just 3,840 tool tokens. The later requests reported a reused connection, stable key, stable parsed tools and instructions, and growing input with the previous items intact. The entire instructions field was attributed zero cached tokens throughout. This merits tracking separately from conversation reuse. The earlier final-call drop did not reproduce. One pair cannot explain routing or determine whether changing instructions would help.

**Drop the extra planning example.** The [second planning registration](../../evals/theories/frozen/astra63_plan_1212_v2.json) required fewer standalone plans. Both arms already combined the plan and inspection in round 2. The example took six rounds versus seven, 32,668 fewer gross tokens and 6.84 fewer seconds. Its second response requested 15 tools and the general cap deferred five. The baseline requested nine and ran all nine. Both used two finds, one plan, one grep, ten patches and one successful 52-test run. The baseline used 17 reads versus 15 with the example. The improvement in this sample does not establish the registered mechanism.

**Keep the seven-read default.** The [read registration](../../evals/theories/frozen/astra63_reads_1212.json) required fewer deferrals and rounds. The treatment executed ten of twelve reads in round 3. The control made a mixed batch of five patches and seven inspections, so its two deferred inspections were due to the general ten-tool limit. Neither arm reduced deferrals. The treatment took eight rounds versus seven, 18,392 more gross tokens and 2.81 more seconds. It used a standalone plan where the control combined planning with reads. Both used two finds, one plan, ten patches and one successful 52-test run. Control executed 18 reads and treatment 17. The configuration activated, but differing batch composition prevents isolating its effect on time.

**Keep diagnostics and leave model-facing behavior unchanged.** The three proposed interventions missed their predeclared advancement gates. The next useful cache check is to measure instruction attribution and follow-up reuse on longer tasks. For limits, distinguish read-only batches from mixed batches before selecting a new cohort. The interactive river now shows requested and started calls. The trace inspector shows requested versus recorded batch size when they differ.

## Method and evidence

Registrations used Astra 6.3 high with normal context. Each screen had one arithmetic pair followed by one coding pair. Only the cache test used the bounded discount fixture. Planning and read limits used cancellation with fixed tests, with independent grading and verification after edits. Each pair ran serially in randomized order. Repeated use of the same fixture, uncontrolled cache warmth and sampling variability limit inference. The full offline suite and positive and negative grader checks from the preceding engine screen used the same grader implementations. Local activation checks verified the tool description and session options. Live checks audited serialized model, tier, reasoning, plan description, stable within-cell cache key, session cap, usage and grade.

The [first planning registration](../../evals/theories/frozen/astra63_plan_1212.json) stopped at plan1. A concurrent local install left agent.crypto unavailable at startup. No request was sent by that cell, and no elapsed time was captured for the setup failure. The control remains counted. A fresh registration and seed restarted the screen with a pinned native library. The read screen also used that library. No completed cell was overwritten.

Local evidence is in `~/.local/state/lca/experiments/astra63-followups-1212/`. It includes manifests with source and fixture hashes, engine copies, runners, trajectories, requests, responses, original grades, stderr and workspaces. The first pair in each numbered series is arithmetic, the second coding. Use `python3 results.py` for the table and `python3 summarize.py` for tool and cache detail. Proxy USD uses legacy GPT-6 prices of $10/$1/$50 per million uncached input, cached input and output. This excludes tier and hosted charges and is not verified 6.3 pricing. Gross counts input plus output. Tool counts reflect completed operations.


## Per-cell accounting

| Cell | Arm | Grade | Rounds | Tools | Input | Cached | Uncached | Output | Gross | Seconds | Proxy USD |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| cache0 | baseline | pass | 1 | 0 | 7610 | 3840 | 3770 | 13 | 7623 | 2.55 | 0.04219 |
| cache1 | cache | pass | 1 | 0 | 7611 | 3840 | 3771 | 13 | 7624 | 2.38 | 0.0422 |
| cache2 | cache | pass | 5 | 11 | 50829 | 30592 | 20237 | 1039 | 51868 | 32.88 | 0.28491 |
| cache3 | baseline | pass | 5 | 11 | 49227 | 27520 | 21707 | 1040 | 50267 | 21.9 | 0.29659 |
| plan0 | baseline | pass | 1 | 0 | 7611 | 3840 | 3771 | 13 | 7624 | 2.02 | 0.0422 |
| plan1 | plan | setup failed | 0 | 0 | — | — | — | — | — | unknown | — |
| v2plan0 | plan | pass | 1 | 0 | 7657 | 3840 | 3817 | 12 | 7669 | 2.17 | 0.04261 |
| v2plan1 | baseline | pass | 1 | 0 | 7613 | 3840 | 3773 | 13 | 7626 | 1.87 | 0.04222 |
| v2plan2 | baseline | pass | 7 | 32 | 152800 | 106368 | 46432 | 3994 | 156794 | 71.81 | 0.77039 |
| v2plan3 | plan | pass | 6 | 30 | 120512 | 78976 | 41536 | 3614 | 124126 | 64.97 | 0.67504 |
| reads0 | baseline | pass | 1 | 0 | 7615 | 3840 | 3775 | 13 | 7628 | 2.27 | 0.04224 |
| reads1 | reads | pass | 1 | 0 | 7612 | 3840 | 3772 | 12 | 7624 | 2.07 | 0.04216 |
| reads2 | baseline | pass | 7 | 32 | 149666 | 103680 | 45986 | 3738 | 153404 | 64.96 | 0.75044 |
| reads3 | reads | pass | 8 | 31 | 168182 | 119808 | 48374 | 3614 | 171796 | 67.77 | 0.78425 |
