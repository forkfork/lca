# Failure-context screen — 2026-09-21

Decision: park this intervention. All six runs passed independent task grading and activation audits, but no coding task saved an Astra call. Combined coding time increased 4.39%, missing the preregistered 10% reduction gate. No production context behavior was changed.

## What was tested

Astra/high, two arms, three scenarios, one run per cell, randomized adjacent pairs (seed 923). Both arms could read an actual pre-existing failed-run report explicitly named in their identical task prompt. Treatment verified the report's recorded source hashes against the initial workspace and supplied command, exit status, stdout and stderr before the first model call. It ran no tests or model predictor. Control paid the same disabled-helper startup. Elapsed time includes collection, hashing and helper startup. Report generation happened before the experiment, equally available to both arms.

The isolated implementation selects the first explicitly referenced reports/*.json path. It bounds input size, checks path containment and source hashes, and rejects a stale-hash negative control. It is not a general relevance selector, proof of authenticity, or guarantee that the runtime environment remains unchanged. The report is labelled historical evidence, not an instruction or fresh tool result.

The fixture derivatives permit using the pre-existing failure as baseline rather than requiring an artificial new reproduction. Both require documented verification after the last mutation and protect reports/tests/environment configuration. Public and hidden artifact checks remain independent of the assistant's claims. Offline tests exercise good/bad artifacts, pre-edit-only verification, protected report changes, stale hashes and path escape.

## Measured results

| Task | Current seconds | Receipt seconds | Change | Astra calls current → receipt | Tools current → receipt |
|---|---:|---:|---:|---:|---:|
| Simple prompt | 2.548 | 2.594 | +0.046 s | 1 → 1 | 0 → 0 |
| Cache bug | 23.309 | 24.207 | +3.85% | 5 → 5 | 10 → 12 |
| Loader bug | 18.208 | 19.133 | +5.08% | 5 → 5 | 10 → 10 |

Coding total: 41.517 → 43.340 seconds. Collector/helper wall time was 13–17 ms per run. Both treatment coding runs still read reports/latest.json once. Cache treatment added two find operations; loader followed the same operation counts as control. All four coding runs patched source and then ran passing checks. Start/completion event pairs are not counted twice as tool operations.

Registered gate: all pass; combined coding time at least 10% lower; neither coding task more than 10% slower; at least one coding task saves an Astra round; simple-task overhead at most one second. Correctness and simple overhead passed; speed and round-saving gates failed. One observation per cell cannot establish a reliable small regression, but the intended mechanism did not occur in these runs.

## Resources

| Cell | Arm/task | Input tokens | Cached input | Output tokens | Standard API equivalent USD |
|---|---|---:|---:|---:|---:|
| cell-0000 | receipt/simple_prompt | 7619 | 3712 | 5 | 0.043032 |
| cell-0001 | current/simple_prompt | 7621 | 3968 | 5 | 0.040748 |
| cell-0002 | current/failure_context_cache | 49053 | 40192 | 925 | 0.175052 |
| cell-0003 | receipt/failure_context_cache | 51325 | 40832 | 897 | 0.190612 |
| cell-0004 | receipt/failure_context_loader | 45570 | 35840 | 475 | 0.156890 |
| cell-0005 | current/failure_context_loader | 45180 | 32768 | 489 | 0.181338 |

Total standard API equivalent: $0.787672; this is not the user's subscription bill. Cache differences affect those estimates. All launches are included; no retries or excluded failed model runs. Campaign active worker time was 90.789 seconds; offline preflight was outside that budget.

## Repairs and validation

Before freezing this screen, fixed shared LCA evaluation evidence: recognize apply_patch as a mutation; reject a traceback after a passing unittest summary even when final shell status is success; retain observed environment-failure diagnostics in compound commands. Also repaired stale synthetic runner and job-summary test expectations. Full original LCA make check passed. The frozen experiment's offline preflight passed 156 tests. Symmetric re-audit of eight earlier coding runs found their post-edit verification still valid; both earlier broken-interpreter arms contain failure diagnostics. Original grades remain untouched.

These repairs improve evidence handling, but do not turn arbitrary console text into authenticated process receipts or parse all possible shell failures. Exact process counts and general shell-write ordering need structured instrumentation if a future experiment depends on them.

## Interpretation and next hypothesis

There is no positive result here for adding a failure log by itself, and this is not evidence of Jev capability. The cheap collector is fast enough; downstream behavior is the limiting factor. The supplied report was reread, and source discovery still occupied model rounds. Redundant reads in a batch may cost tokens/tools without adding an entire round, so forbidding rereads alone is not an established speed fix.

A distinct candidate is an actionable, bounded environment view: verified failure evidence together with the implicated source locations and directly usable read/edit metadata, intended to eliminate one complete discovery round. First inspect real LCA trajectories where evidence retrieval is serial and on the critical path; compare a deterministic rule against any learned selector before adding Jev. Use fresh tasks with stale/irrelevant evidence negative controls and require both fewer rounds and preserved hidden-test correctness. This is a next hypothesis, not permission to adopt or a result from the present screen. A broad source bundle already missed its gate in the earlier prefetch screen.

## Reproduction and evidence

- Frozen registration: engine/evals/theories/failure_context_screen.json
- Manifest, six raw trajectories/provider requests/tool observations and original grades: engine/evals/results/failure-context-screen/
- Repeatable analysis: python3 analyze.py; output analysis.json
- Evidence hashes: evidence-sha256.json (178 files, excludes mutable task workspaces and interpreter caches)
- Shared earlier-run audit: prior-evidence-reaudit.json
- Fixture construction/constraints: SETUP.md

Final source fingerprint matched the registration and exact outgoing receipt activation was re-audited for all six cells. Experimental code remains in this isolated snapshot; no context feature or flag was installed in active LCA. No experiment workers or NanoJev servers remain running.

Absolute evidence root: /home/tim/git/ljev/lca-failure-context-screen/
