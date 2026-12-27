# Drop full Lua end-line listings for known-function lookup

[Offline registration](../../evals/theories/outline_offline_1225.md).
One query per named declaration, charging the complete listing every time.
The start-only reader stops before the next declaration or at EOF. The
compiler reader stops at the exact end. Both read the selected function.

| Frozen Lua file | Queries | Start only B | With ends B | Delta B |
|---|---:|---:|---:|---:|
| core | 34 | 90,030 | 93,492 | +3,462 |
| tui | 130 | 673,491 | 746,241 | +72,750 |
| tui_effects | 19 | 30,205 | 30,186 | −19 |
| Total | 183 | 793,726 | 869,919 | +76,193 |

The extra digits and separators cost 81,902 bytes to avoid 5,709 bytes
of reads. The 9.6% increase misses both the pooled target and the tui
guardrail. Synthetic checks passed. Manual endpoint checks included core
22–28, tui 34–51 and the three renderers at 41–75, 77–121 and 123–152.
No model calls or spend. This tests a listing format against a strong
start-line baseline. It says little about unfamiliar-file discovery,
reused listings, or model latency. No runtime change.

## Trace diagnostic

Run `python3 evals/trace_sizes.py --calls LOG.jsonl` to group tool results
by originating model call. Introduced bytes count UTF-8 model_message once.
History bytes count each appearance in logged model_request messages,
including the first. These are logical bytes before provider formatting,
not token usage, cache misses or savings. Multiple tools of the same name
within a model call are pooled.

Across five most recently modified logs (two contributed no tool results),
run accounted for 71,498,743 of 84,853,375 history bytes (84.3%).
Two long sessions dominate. In lca-20261217-184616-770364-6d6cc55a.log.jsonl
call 3:3, a multi-file shell read contributed 19,842 bytes and appeared
in 2,162,778 history bytes. Turn 22 calls 4–5 included both symbol
searches and implementation details. A signature alone cannot supply
those details. Next inspect whether overlapping shell excerpts from
unchanged revisions could be narrowed without losing required evidence.
Do not infer waste from repeated history.

Frozen inputs, compiler prototype, checks, hashes, ranges, per-call and
aggregate reports are in ~/.local/state/lca/experiments/outline-1225/.
Raw traces remain at the paths recorded in logs and log.sha256.
