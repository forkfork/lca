# Navigation context screen — 2026-09-21

Decision: park under the registered all-gates rule. There is a positive mechanism signal, but this screen did not pass its simple-control latency gate. No production context behavior is adopted.

Both coding tasks skipped one discovery round (five to four Astra calls), passed independent public/hidden artifact checks and final-edit verification, and finished faster. Combined coding latency was 45.330 → 33.033 seconds, a 27.13% reduction. The simple control increased 1.789 seconds, exceeding its one-second tolerance. These are single observations on previously used diagnostic tasks, not a reliable effect estimate or fresh-task validation.

## Intervention and controls

The earlier receipt-only screen failed because Astra still spent its first turn reading README/report and discovering source paths. This version prepares exactly that initial navigation context: actual native read results for README and the explicitly named report, plus an actual depth-three find result. It supplies no source contents, diagnosis, proposed patch or model prediction. Outputs are labelled repository evidence and capped at 24KB. Both arms use the same prompt, fixture, tool inventory, Astra/high, and disabled earlier receipt collector. Preparation time and its three native tool operations are counted.

The collector is an eval-only Lua file in an isolated snapshot, invoked before the first model call. No installable runtime source changed. Its trigger is a README reference in the task; the report is read only when explicitly named. This is a deterministic first-batch heuristic, not Jev and not a general learned environment selector.

Registered fresh six-cell screen, seed 925, $3 standard API-equivalent between-run threshold, 480 active seconds. Advance only if all tasks/activation pass, combined coding time falls at least 10%, neither coding task slows over 10%, at least one coding task saves a call, and simple overhead is at most one second. The last gate failed; it is not waived after observing the outcome.

## Results

| Task | Current seconds | Navigation seconds | Change | Astra calls | Total tool operations |
|---|---:|---:|---:|---:|---:|
| Simple control | 1.985 | 3.774 | +1.789 s | 1 → 1 | 0 → 0 |
| Loader fix | 22.240 | 12.056 | −45.79% | 5 → 4 | 11 → 9 |
| Cache fix | 23.090 | 20.977 | −9.15% | 5 → 4 | 9 → 10 |

All six tasks passed. Coding preparation took 2.285 ms and 2.049 ms. In both treatment trajectories, the first model response requests relevant source files; neither repeats README/report reads or directory finding. Source inspection, editing and post-edit verification remain present. The cache treatment uses one more total tool operation because its upfront inventory counts; the benefit is eliminating a model round, not necessarily reducing local work.

The simple task triggers no collection and receives no extra context. Its recorded provider request total was 3.545 s in treatment versus 1.715 s in control, while the disabled entry collector took 0.000601 versus 0.000411 ms. The shared Python helper took 12.576 versus 12.980 ms. The elapsed difference is concentrated in the provider request, consistent with timing variability rather than local collection overhead. This diagnosis does not establish that the control regression is random or justify ignoring the registered failure.

## Resources and validity

| Cell | Arm/task | Input tokens | Cached input | Output tokens | API-equivalent USD |
|---|---|---:|---:|---:|---:|
| cell-0000 | navigation/simple_prompt | 7618 | 3968 | 5 | 0.040718 |
| cell-0001 | current/simple_prompt | 7621 | 3712 | 12 | 0.043402 |
| cell-0002 | current/failure_context_loader | 45897 | 32640 | 590 | 0.194710 |
| cell-0003 | navigation/failure_context_loader | 36811 | 20224 | 370 | 0.204594 |
| cell-0004 | current/failure_context_cache | 48688 | 40064 | 876 | 0.170104 |
| cell-0005 | navigation/failure_context_cache | 41086 | 24704 | 850 | 0.231024 |

Fresh screen total: $0.884552 standard API equivalent; active worker time 84.879 seconds. This is not the user's subscription bill. Including the interrupted first version, today's nine launches total $1.193876 standard API equivalent. No missing-cost run was treated as free.

The new snapshot passed 159 offline tests, including collector behavior, actual native inventory auditing and final-mutation grading. All six live activation audits passed: exact initial context reached serialized provider requests, native reads match fixture text, inventory matches files, preparation events are counted and timing includes preparation. Source fingerprint matches the frozen manifest. Evidence hashes cover 176 files. All event counts distinguish tool completion from tool-start notifications.

## Broken test infrastructure fixed

Version 1 stopped after three launches because find returned ./path and its audit expected path. The unfinished comparison remains preserved at /home/tim/git/ljev/lca-navigation-screen with its raw data and incomplete-accounting.json. It is excluded from the new paired result. The corrected audit normalizes path spelling and has a regression using actual native results.

That assertion also exposed a controller defect: audit AssertionError escaped before resource totals and final failure state were saved. Active LCA evals/campaign.py now catches it, provides a nonempty error even for a blank assertion, saves known cost/elapsed/completed failure, clears running and halts. Regression tests cover both blank and named assertions and block automatic resume. Focused campaign tests and full original LCA make test passed; log: full-tests.log. Existing user changes were preserved.

The copied cache derivative grader also accepted a pass after the first edit despite a later mutation. It now uses the shared final-mutation helper, with a pass-then-edit negative test. The previous four coding trajectories still pass the stronger check. Historical graders and results were not overwritten.

## What this buys us

The strongest signal is behavioral: an initial batch of cheap, task-referenced observations removed a model round on both coding tasks. Earlier broad source packing and receipt-only context did not reliably do this. The useful prediction target appears to be the whole next independent inspection batch, not a single log or an arbitrary bundle of source.

There is still no demonstrated need for Jev: this baseline uses a cheap rule. A learned selector would need to beat it on deciding when to trigger, which observations to include, and when to abstain in larger or misleading workspaces. Evidence from stale reports, irrelevant README references, broad repositories and different task types is missing. Content collection here is bounded in output/depth, not established as safe or fast at production repository scale.

Before proposing another live comparison, improve the timing-control design explicitly and prospectively: distinguish measured collector overhead from provider variability, retain whole-task latency, and use fresh tasks with irrelevant-context negative cases. Do not rerun until a favorable simple-control sample appears or silently loosen this run's rule. Today's outcome supports a concrete hypothesis for a redesigned experiment; it does not authorize production adoption.

## Evidence

- Frozen theory: engine/evals/theories/navigation_screen_v2.json
- Manifest/raw provider requests/responses/tool observations/original grades: engine/evals/results/navigation-screen-v2/
- Reproduce analysis: python3 analyze.py; output analysis.json
- Raw evidence hashes: evidence-sha256.json
- Original infrastructure validation: campaign-tests.log and full-tests.log
- Setup and limitations: SETUP.md

No experiment workers or NanoJev servers remain running. Production context behavior is unchanged; the only new active-LCA code change this turn is the campaign failure-accounting fix and its regression tests.

Absolute evidence root: /home/tim/git/ljev/lca-navigation-screen-v2/
