# Agent Notes

- After changing Lua source, scripts, bins, or rockspecs, run `make local` so the local LuaRocks install matches the checkout.
- For behavior changes, run the narrow relevant test first, then `make test` when the change touches shared code.
- Use `make check` when you want both the local LuaRocks install and the full Lua test suite.
- LCA run logs persist under `$XDG_STATE_HOME/lca/logs` (default `~/.local/state/lca/logs`); older logs may remain in `/tmp/lca/logs`. For reported failures, start with `python3 scripts/inspect-trace.py --failures` (latest run), or supply an explicit `<log.jsonl>`. Use the default view and `--call` to inspect surrounding calls before inferring retries or recovery. Diagnose from structured failure flags, not keyword matches in tool output or the saved conversation alone. Avoid dumping token chunks or full prompts unless needed for the specific failure.

## Frugal maintenance

- `make local` and `make test` report one line per successful step/suite; failures retain captured diagnostics. Use `VERBOSE=1` for live output, or `make test TESTS=tests/test_tui.lua` for a focused suite.
- Use the injected project map and already-returned evidence before listing files. Search the smallest relevant path; request filenames first when locating code, then bounded source context. Do not repeat overlapping reads of unchanged code.
- For small edits, skip routine progress narration and extra plans; inspect, edit with a regression test, verify, and summarize. Keep relevant tests and failure diagnostics intact.
- Bound output at its source where supported. For noisy verification outside these targets, capture output and show a success summary or failure diagnostics without masking the command's exit status.
## Hypothesis experiments

- Before designing or running any hypothesis experiment, read `evals/EXPERIMENTS.md` and follow its invariants and workflow. This includes registration, small screens, independent grading, evidence preservation, and a recorded decision; a screen never establishes adoption.
- Match acceptance to the goal. For simplification, name the rule, branch, state or model obligation removed, account for complexity added elsewhere, and predeclare acceptable regressions. Comparable performance can qualify for validation. No universal speedup or token savings threshold applies.
- For efficiency, weigh the smallest worthwhile gain against how often users benefit, maintenance cost and risk. A small, repeatable gain can justify a simple change. Before running, distinguish what earns another test from what would justify adoption.
