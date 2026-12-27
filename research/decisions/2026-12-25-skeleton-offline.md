# Advance whole-file skeletons to live screen design

[Registration](../../evals/theories/skeleton_offline_1225.md).
[Maki](https://maki.sh/) motivated a different baseline from the earlier
[start-line comparison](2026-12-25-outline-offline.md).

| File | Whole B | Skeleton B | Selected source B | Combined B | Reduction | Skeleton then whole B |
|---|---:|---:|---:|---:|---:|---:|
| tui_effects.lua | 18,687 | 991 | 6,405 | 7,396 | 60.42% | 19,678 |
| runtime/policy.py | 1,917 | 374 | 737 | 1,111 | 42.04% | 2,291 |

Both clear the 30% gate. A Lua compiler listing and Python AST supplied
ranges. All preregistered spans were retained exactly. Truncation failed
both checks. Both mechanical edits produced identical files and passed
public, hidden, scope, surgical edit and verification gates. The unedited
fixture failed. The Lua check establishes evidence coverage only.

These are raw source bytes with known targets, no model calls or spend.
Direct targeted reads cost less on both files. A full fallback after the
index adds 5.3% and 19.5% respectively, before any partial reads. The
observed effects session used shell excerpts, so the whole-file baseline
is hypothetical. No production change.

Next compare normal LCA with an optional outline tool on simple_prompt
and two unfamiliar navigation tasks. Audit selection, fallback, extra
responses and verification. Measure cost including cache and elapsed time
against natural shell use. Register separately before live calls.

Frozen inputs, measure.py, outline.py, hashes, skeletons, selected source,
grades and results: ~/.local/state/lca/experiments/skeleton-1225/. Replay
in a fresh directory containing just the paths in frozen.sha256 with
python3 measure.py.
