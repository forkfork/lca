# Predicting an initial source read · 13 December 2026

Two separate screens on Astra 6.3 high priority. For a single identifier with an underscore or opening parenthesis, the prototype searches local Python, Lua and C source for a matching definition. It skips ambiguous matches. One unique match supplies up to 32 tagged lines, rejecting results over 4,500 bytes. The treatment also explains that this supplied inspection satisfies the pre-edit read requirement. The original user message stays intact. This tests the combined behavior, so the guidance effect is unresolved. The excerpt is a separate user-role data message in an isolated eval driver. Production would need to respect executor scope, user instructions about execution, project boundaries and untrusted content. No change to the installed harness.

Frozen sources, launch order, scripts, prompts, outgoing requests, responses, workspaces and independent grades are under `~/.local/state/lca/experiments/astra63-{predict,predvk}-1213`. Each screen has one observation per cell. Checks compare the exact supplied inspection on every outgoing request. Both include an arithmetic control with no lookup. The search and read happen before the driver timer. Tables retain original driver seconds and model tools only. For a setup-inclusive approximation, wall.py in predvk subtracts run-config.json mtime from trajectory.json mtime, excluding independent grading. These local timestamps are a cross-check, not instrumented timings. Change subtracts the paired baseline. Input includes cache hits. Proxy weights per million are 10 uncached, 1 cached and 50 output.

## [Python and Lua](../../evals/theories/frozen/astra63_predict_1213.json)

**Advance named-function prediction to fresh validation.** All six grades and regrades passed. In vk3 and vk4 the first response edited and attached a successful local test. The controls vk2 and vk5 inspected source and tests across two responses before editing. The Python control also ran extra list and iterator assertions. The independent graders checked both versions against hidden cases. No task needed a second lookup in treatment.

Coding responses fell 8 to 4 and model tools 11 to 4. Including two searches and two reads, operations fell 11 to 8. Input fell 70,923 to 34,346 (−51.6%), uncached 12,939 to 9,770 (−24.5%), output 738 to 360, proxy 0.224274 to 0.140276 (−37.5%). Recorded elapsed fell 26.700 to 12.996 seconds. Setup-inclusive estimates were 26.761 and 13.075 seconds. Both tasks named a unique function and both faults fit within its first 32 lines. These tasks appeared in earlier experiments and do not support broad adoption.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7708 | 3840 | 3868 | 5 | 1.671 | 0.04277 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 5 | 2.734 | 0.04267 |  |
| | | Change | 0 | 0 | 0 | 10 | 0 | 10 | 0 | -1.063 | 0.0001 | |
| 2 | base | py_last | 4 | 6 | 1 | 37404 | 29696 | 7708 | 432 | 13.169 | 0.128376 | grep 2, read 2, apply_patch 1, run 1 |
| 3 | verify | py_last | 2 | 2 | 1 | 17687 | 12544 | 5143 | 177 | 6.065 | 0.072824 | apply_patch 1, run 1 |
| | | Change | -2 | -4 | 0 | -19717 | -17152 | -2565 | -255 | -7.104 | -0.055552 | |
| 4 | verify | lua_negative | 2 | 2 | 1 | 16659 | 12032 | 4627 | 183 | 6.931 | 0.067452 | apply_patch 1, run 1 |
| 5 | base | lua_negative | 4 | 5 | 1 | 33519 | 28288 | 5231 | 306 | 13.531 | 0.095898 | grep 1, read 2, apply_patch 1, run 1 |
| | | Change | -2 | -3 | 0 | -16860 | -16256 | -604 | -123 | -6.6 | -0.028446 | |

## [Valkey](../../evals/theories/frozen/astra63_predvk_1213.json)

**Advance to broader validation.** All six original and independent grades passed. Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753 with standalone test guidance in the fixture. Both prompts used parentheses explicitly. Bare memtoull did not trigger in offline probes. Both tasks passed hidden C tests, regression against fixed and original sources, scope and diff checks.

- memtoull() vk4 received src/util.c lines 242–273. Its first response requested the adjacent lines 274–309 and 224–241 in parallel with other inspection. It edited in response two. The control vk5 first located the implementation and edited in response three. Responses fell 5 to 4, input 60,712 to 47,780 (−21.3%), proxy 0.241296 to 0.216868 (−10.1%). Counting prediction, operations rose 10 to 11. The report script's inactive and duplicate warnings track an unrelated inline-check experiment. The actual prediction was present and the control checked original and fixed builds separately.
- sdstrim() vk3 supplied no inspection because both src/sds.c and deps/libvalkey/src/sds.c define it. The treatment tested the original first. Control vk2 hit an unrelated link failure before repairing its test. The two-response difference is not evidence of useful prediction.

Pooled coding responses fell 12 to 9 and model tools 23 to 20. Including two searches and one read, operations tied at 23. Input fell 164,320 to 114,974, uncached 25,824 to 23,198, output 3,742 to 3,248, proxy 0.583836 to 0.486156. Driver elapsed fell 77.643 to 63.942 seconds. Setup-inclusive estimates were 77.877 and 64.194 seconds. Future tests should instrument setup directly, include ordinary requests without symbol hints, ambiguous and wrong guesses, no-execution instructions and longer multi-file tasks. No default change from either screen.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7708 | 3840 | 3868 | 5 | 3.304 | 0.04277 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7699 | 3840 | 3859 | 5 | 2.383 | 0.04268 |  |
| | | Change | 0 | 0 | 0 | 9 | 0 | 9 | 0 | 0.921 | 9e-05 | |
| 2 | base | valkey_sds | 7 | 13 | 3 | 103608 | 88960 | 14648 | 2142 | 43.551 | 0.34254 | grep 2, find 1, run 3, read 4, apply_patch 3 |
| 3 | verify | valkey_sds | 5 | 11 | 3 | 67194 | 54528 | 12666 | 1762 | 34.92 | 0.269288 | grep 3, find 1, run 3, read 2, apply_patch 2 |
| | | Change | -2 | -2 | 0 | -36414 | -34432 | -1982 | -380 | -8.631 | -0.073252 | |
| 4 | verify | valkey_util | 4 | 9 | 2 | 47780 | 37248 | 10532 | 1486 | 29.022 | 0.216868 | grep 2, find 1, read 2, run 2, apply_patch 2 |
| 5 | base | valkey_util | 5 | 10 | 3 | 60712 | 49536 | 11176 | 1600 | 34.092 | 0.241296 | grep 2, find 1, run 3, read 2, apply_patch 2 |
| | | Change | -1 | -1 | -1 | -12932 | -12288 | -644 | -114 | -5.07 | -0.024428 | |
