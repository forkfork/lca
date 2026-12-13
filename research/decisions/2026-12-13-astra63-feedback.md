# Verification feedback on Astra 6.3

## Decisions

**Advance automatic verification to fresh validation.** On the two coding tasks it took seven responses instead of ten, with nine tools and three checks in each arm. Elapsed fell from 30.421s to 19.786s (35.0%). The threshold control accounted for 7.35s of the difference. One sample cannot establish a stable speedup. Uncached input fell only 3.1% because many avoided tokens were cached. The estimated cost fell 11.3%.

**Advance pass-line suppression to fresh validation.** Model responses stayed at ten. Uncached input fell from 18,966 to 10,236 (46.0%). The estimated cost fell 31.3% and time fell 8.1%. On migration, the first failing tool output sent to the model was 841 characters including the tool wrapper, compared with 12,410 for the control. The error, traceback, assertion and overall count survived. Each passing report was 218 characters in the compact arm. This finding is specific to verbose unittest output.

**Advance the combination to a broader comparison against production.** Adding compact feedback to automatic verification reduced uncached input from 22,039 to 9,707 (56.0%) and estimated cost by 40.5%. Both used seven responses and three checks. The compact arm made one extra read, generated 7.8% more tokens, and ran 1.258s slower on migration. Pooled time fell 7.5%. More cache hits contributed to the large uncached saving. The three screens did not directly compare the combination with production.

All 18 cells passed grading, regrading and activation. No transport or protocol failures. Every migration agent identified test_wire_contract_007, observed a real failed verification between edits and finished green. Each arm used only the requested checks, without duplicates. Total proxy including arithmetic controls was $1.77904. Keep both prototypes out of production. Next use independent real projects with noisy and quiet suites, mixed stdout, changed verifiers, failing baselines, cancellation and explicit opt-out. Include long-running checks and meter the time, bytes and calls of every automated execution.

## Method and boundaries

Three separate matched screens compared one factor at a time. The third isolates the incremental effect of compact output with automatic verification already on. Do not add the percentage savings or treat different baselines as a direct comparison. Each screen used a no-tool arithmetic control and two synthetic Python tasks, one attempt per arm and task, high reasoning, priority, shuffled pair and arm order with arithmetic first. The last screen drew baseline first in all three pairs. The tasks repeat across screens. These are short discovery runs with no uncertainty estimate.

- **Threshold** changes one free-shipping boundary. Hidden cases check members, nonmembers, fractional inputs and unchanged behavior on either side.
- **Migration** first changes only the API version. The user explicitly requires observing the compatibility failure before fixing encoding. The public suite has 160 cases, but only one checks the exact new encoding. The remaining migration cases check the return type and deliberately generate verbose output. Hidden tests exercise padding, zero, larger values and the legacy branch. This measures failure recovery under a prescribed workflow. It does not establish autonomous diagnosis on difficult bugs.
- **Automatic** checks use a fixed fixture command, python3 verify.py. The driver matches a known prompt and verifier before arming the hook. After a successful patch batch without run, the harness checks verifier bytes again, runs the command and includes its result with the final patch. This experiment does not grant general command authority. Offline mock-provider probes saw no auto-run for a different verifier, missing authorization, a failed patch or a read-only turn. Live checks exercise success, failure and subsequent success. Cancellation in flight, a verifier modified during execution, nested dependencies, budgets, asynchronous edits and unrelated failures remain unvalidated.
- **Digest** removes verbose passing-case lines in the model-visible message only for the fixed command. Raw tool results remain available in event traces. It is a narrow pattern match, not a production log parser. A robust implementation needs to recognize complete lines and fail open on unknown output, including diagnostics resembling passing tests. Both arms execute the real tests. No estimated savings for quiet suites or arbitrary shell commands.

Offline contract checks accepted known solutions and rejected original code, an altered verifier and a hard-coded migration result. Activation checks covered model and reasoning settings, tool declarations, actual calls, failed evidence on the next provider request, successful post-edit checks and independent workspace regrades. The regrade repeats the same grader. It is independent of the assistant's claims, not a second specification. Expected exit 1 from the first migration check is included in every arm's time and cost.

Source signals were the earlier hook3 1:2 and the local 20261213-144232 trace at 4:5 and 5:4. Those commands ran the LCA suite for roughly 93s apiece. They were separate turns. This motivates counting checks and watching test output, without assuming redundant execution. The new Python fixtures use a different test-output format. The incremental comparison follows auto2 1:2 and digest2 1:3.

Frozen evidence under ~/.local/state/lca/experiments/astra63-feedback-1213/ and astra63-paired-1213/ includes source trees, manifest hashes, scenario files, mock preflights, raw provider requests and responses, tool events, grades, regrades and proxy accounting. The cell name identifies the subdirectory. Automated checks are counted as tools. Input includes cache hits. Changes subtract the screen's own baseline. The proxy uses $10/$1/$50 per million uncached input, cached input and generated tokens. Actual billing is unknown.

## [Registration for auto](../../evals/theories/frozen/astra63_feedback_auto_1213.json)

| Cell | Arm | Task | Model | Tools | Checks | Input | Cached | Uncached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| auto0 | base | simple_prompt | 1 | 0 | 0 | 7624 | 3840 | 3784 | 5 | 2.03 | 0.04193 |  |
| auto1 | auto | simple_prompt | 1 | 0 | 0 | 7650 | 3840 | 3810 | 5 | 2.408 | 0.04219 |  |
| | | Change | 0 | 0 | 0 | 26 | 0 | 26 | 0 | 0.378 | 0.00026 | |
| auto2 | auto | migration | 4 | 5 | 2 | 40967 | 30336 | 10631 | 355 | 11.785 | 0.154396 | read 1, apply_patch 2, run 2 |
| auto3 | base | migration | 6 | 5 | 2 | 60155 | 49408 | 10747 | 356 | 15.07 | 0.174678 | read 1, apply_patch 2, run 2 |
| | | Change | -2 | 0 | 0 | -19188 | -19072 | -116 | -1 | -3.285 | -0.020282 | |
| auto4 | auto | threshold | 3 | 4 | 1 | 26992 | 19584 | 7408 | 211 | 8.001 | 0.104214 | read 2, apply_patch 1, run 1 |
| auto5 | base | threshold | 4 | 4 | 1 | 35124 | 27264 | 7860 | 220 | 15.351 | 0.116864 | read 2, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -8132 | -7680 | -452 | -9 | -7.35 | -0.01265 | |

## [Registration for digest](../../evals/theories/frozen/astra63_feedback_digest_1213.json)

| Cell | Arm | Task | Model | Tools | Checks | Input | Cached | Uncached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| digest0 | digest | simple_prompt | 1 | 0 | 0 | 7624 | 3840 | 3784 | 5 | 2.006 | 0.04193 |  |
| digest1 | base | simple_prompt | 1 | 0 | 0 | 7625 | 3840 | 3785 | 5 | 1.56 | 0.04194 |  |
| | | Change | 0 | 0 | 0 | -1 | 0 | -1 | 0 | 0.446 | -1e-05 | |
| digest2 | digest | migration | 6 | 6 | 2 | 50067 | 44800 | 5267 | 424 | 16.485 | 0.11867 | read 2, apply_patch 2, run 2 |
| digest3 | base | migration | 6 | 6 | 2 | 61531 | 50432 | 11099 | 435 | 17.783 | 0.183172 | read 2, apply_patch 2, run 2 |
| | | Change | 0 | 0 | 0 | -11464 | -5632 | -5832 | -11 | -1.298 | -0.064502 | |
| digest4 | base | threshold | 4 | 4 | 1 | 35131 | 27264 | 7867 | 215 | 10.343 | 0.116684 | read 2, apply_patch 1, run 1 |
| digest5 | digest | threshold | 4 | 4 | 1 | 32233 | 27264 | 4969 | 207 | 9.356 | 0.087304 | read 2, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | -2898 | 0 | -2898 | -8 | -0.987 | -0.02938 | |

## [Registration for paired](../../evals/theories/frozen/astra63_feedback_paired_1213.json)

| Cell | Arm | Task | Model | Tools | Checks | Input | Cached | Uncached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| paired0 | base | simple_prompt | 1 | 0 | 0 | 7650 | 3840 | 3810 | 5 | 2.043 | 0.04219 |  |
| paired1 | paired | simple_prompt | 1 | 0 | 0 | 7651 | 3840 | 3811 | 5 | 1.717 | 0.0422 |  |
| | | Change | 0 | 0 | 0 | 1 | 0 | 1 | 0 | -0.326 | 1e-05 | |
| paired2 | base | migration | 4 | 5 | 2 | 40989 | 26368 | 14621 | 352 | 12.039 | 0.190178 | read 1, apply_patch 2, run 2 |
| paired3 | paired | migration | 4 | 6 | 2 | 33201 | 28032 | 5169 | 404 | 13.297 | 0.099922 | read 2, apply_patch 2, run 2 |
| | | Change | 0 | 1 | 0 | -7788 | 1664 | -9452 | 52 | 1.258 | -0.090256 | |
| paired4 | base | threshold | 3 | 4 | 1 | 27002 | 19584 | 7418 | 222 | 11.018 | 0.104864 | read 2, apply_patch 1, run 1 |
| paired5 | paired | threshold | 3 | 4 | 1 | 24122 | 19584 | 4538 | 215 | 8.04 | 0.075714 | read 2, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | -2880 | 0 | -2880 | -7 | -2.978 | -0.02915 | |
