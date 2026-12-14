# Local goal dispatcher · advance to a live screen only

[Offline contract and proposed comparison](../../evals/goals/README.md).
LCA d9d7044. The scripted provider drove real native calls, file edits and
attached shell verification. The external file grader accepted the fixed
fixture and rejected the broken one. All 14 synthetic lifecycle assertions
passed, including a passing check invalidated by a subsequent edit.

| Repair | Mode | Correct | Turns | Simulated replies | Scripted responses | Tools |
|---|---|---|---:|---:|---:|---:|
| One turn | Manual | yes | 1 | 0 | 2 | 2 |
| One turn | Goal | yes | 1 | 0 | 2 | 2 |
| Staged | Manual | yes | 2 | 1 | 4 | 3 |
| Staged | Goal | yes | 2 | 0 | 4 | 3 |

No live model usage or spend. Provider timing, cache, tokens and inference
cost are unavailable. These are deterministic routing checks. Both the
intermediate stop and the model's intent were scripted. The check is known
in advance. This cannot establish the value of autonomous continuation.
Record live first-stop opportunities and independent grades before evaluating
a default. No runtime integration. Frozen scripts, hashes and offline.log
live in ~/.local/state/lca/experiments/goal-local-1214.

Reproduce from the repo root with LuaRocks dependencies installed.

```sh
eval "$(luarocks --lua-version=5.5 path --bin)"
python3 evals/goals/check.py
```
