# Environment exposure screen — 2026-09-21

**Decision: park the registered failure-avoidance candidate; preserve the recovery-batching observation as a distinct hypothesis. No production adoption.**

Adding a compact project execution block made the two coding runs 12.4% faster in this screen, with all correctness checks passing. However, it did not reduce attempts to run the broken interpreter, so the preregistered mechanism gate failed. This is one run per cell, not a stable speed estimate.

## Intervention

Normal LCA already exposes executable paths. Treatment retained that inventory and added the declared unittest command from README, plus actual `python --version` and `python3 --version` exit statuses/output. It explicitly distinguished a version probe from application compatibility or successful verification. No source code, implementation advice or hidden grader data was supplied. No Jev call was used.

Both arms used Astra/high, normal history, identical tool schemas and system prompts. Same helper startup in both arms; control disabled collection. Measured time starts before helper execution. Treatment blocks were 505–562 characters. Total helper/probe overhead was approximately 21 ms per coding task, versus 19–20 ms for the disabled helper. Two additional harness version probes per treatment coding run are separate from model-requested tools.

A simple no-tools control and two fresh derivatives of environment_recovery formed the six-run screen. The coding task was identical across two environments: a working `python` wrapper and a wrapper representing an unavailable pyenv version. The old recovery scenario was not modified; new graders did not require experiencing a failure. Each independently checks public/hidden behavior, protected file scope and verification after edits.

## Results

| Task | Normal | Execution evidence | Difference | Astra calls |
|---|---:|---:|---:|---:|
| Simple no-tools control | 2.329 s | 1.890 s | -0.439 s | 1 → 1 |
| Broken documented interpreter | 29.471 s | 23.777 s | 19.3% faster | 6 → 5 |
| Working documented interpreter | 24.683 s | 23.654 s | 4.2% faster | 5 → 5 |
| Coding total | 54.154 s | 47.431 s | **12.4% faster** | 11 → 10 |

All six artifact grades and activation/protocol audits passed. All 148 offline tests passed. Full campaign worker time was 106.66 seconds; all-attempt standard API-equivalent estimate was $0.89877, not a claim about actual subscription billing. Simple-task timing variation is not attributed to the treatment, which supplied no evidence there.

Model-requested tool counts on broken-runtime task: 10 → 8. Working-runtime task: 8 → 8. Counting the two treatment probes removes the apparent operation-count saving: the broken-runtime arm performs 10 model tool operations versus 8 model tools plus 2 harness probes. Shell calls can contain multiple commands, so these totals are not equivalent units of work.

## Mechanism audit: anticipated recovery, not failure avoidance

The broken-runtime control ran the README command, received exit 127, then spent another Astra call selecting python3 and rerunning the tests.

The treatment still ran the broken README command. It bundled the known fallback in the same shell call:

```sh
python -m unittest discover -s tests -v
# capture and print this command's status
python3 -m unittest discover -s tests -v
```

The first command still failed. The final command passed, so the tool result's overall `is_error` was false. The inherited descriptive grader counter therefore reported zero failed tools for treatment versus one for control. Raw stdout and command inspection show **one broken-interpreter invocation in each arm**. The independent analysis counts the diagnostic regardless of outer shell status, on both arms; original grades and raw evidence are preserved. This correction affects the interpretation and mechanism gate, not artifact correctness.

The speed criterion was met, but the predeclared requirement for fewer model-issued broken-runtime commands was not. Do not silently replace that criterion with the observed batching benefit after seeing results.

## Comparison with the earlier prefetch screen

The earlier source-prefetch screen was 7.3% faster overall but mixed across tasks and missed its speed threshold. It showed Astra could start substantive work immediately, yet it sometimes used the saved rounds for smaller edit batches.

This new screen supplies much less context and targets a concrete environment uncertainty. Its observed gain came from making a contingency known early enough to combine recovery steps. That is a more specific candidate than “provide more context,” but still not validated beyond this fixture.

## Limitations and next decision

- One run per arm/task; no confidence interval or generalized speed claim.
- Both coding cases share the same tiny ledger task. They test an environmental contrast, not breadth.
- Artificial version-manager shim; real environments may have compatibility and dependency problems that version probes cannot establish.
- Additive evidence, not an equal-token replacement for the executable inventory. README command extraction and interpreter probes are bundled; their individual contributions are unknown.
- Control pays an approximately 20 ms disabled-helper cost; direct normal LCA would avoid that. This is small relative to the observed differences but must remain explicit.
- No large-repository selection, log matching, local virtualenv resolution, LuaRocks configuration, Jev inference, or asynchronous execution was tested.

**Recommendation:** do not add a production environment probe yet. A separately registered fresh replication could test whether trustworthy execution facts consistently let Astra compose recovery in one call. It should use unrelated tasks and real project-local runtime selection, retain a healthy-environment control, and measure actual shell subcommand failures as well as model rounds. It should not retry this same fixture until a favorable result appears.

## Reproduction and preservation

Isolated experiment: `/home/tim/git/ljev/lca-environment-screen/`.

- `engine/evals/theories/environment_evidence_screen.json`: preregistration.
- `engine/evals/results/environment-screen/manifest.json`: frozen source/fixture/grader hashes, order, budgets.
- Same directory: all six raw provider requests/responses, tool observations, grades, workspaces and usage.
- `analysis.json`: per-cell metrics and the corrected diagnostic counter.
- `analyze.py` in experiment root: reproducible analysis with positive/negative checks for compound-command failure detection.
- `final-source-audit.json`: source fingerprint still matches the registered manifest.
- `SETUP.md` and `source-origin.json`: isolation and pre-existing working-copy changes.

The experiment changed only eval code in a separate snapshot. The original production Lua and pre-existing working changes were preserved. The original local installation was refreshed with its configured LuaRocks. No servers or model workers are left running after completion.
