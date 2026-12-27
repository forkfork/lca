# Valkey C index passes the offline gate

Keep compact C discovery opt-in for live screening. No model calls or API
spend. The [first gate](../../evals/theories/valkey_index_offline_1226.md)
checked named lookups. A [second gate](../../evals/theories/valkey_compact_offline_1226.md)
reused those targets to diagnose truncation. Neither measures model behaviour.

| Valkey 8522802f, src/*.[ch] | Signatures | Compact on overflow |
|---|---:|---:|
| Files processed without tool error | 248 | 248 |
| Total output bytes | 461,594 | 419,465 |
| Truncated files | 26 | 8 |
| Partial parse warnings | 37 | 37 |
| Targets visible without filter | 9/12 | 11/12 |
| Filtered ranges correct | 12/12 | 12/12 |

The compact treatment retains signatures when possible and falls back
to ranges and names only if more entries fit. All previously untruncated
responses and all filtered responses were unchanged. Six files had no
matching declarations. Even compact output omitted processCommand in
server.h. Each individual response met the 6,100 byte bound. Median
compact invocation time was 20.8 ms, including interpreter startup.

The 12 filtered queries returned 6,012 bytes vs 34,767 for LCA grep.
Grep returns references and source context, which can enable an immediate
edit. Most of the difference came from addReply and freeClient. The
filtered index median was 25.8 ms vs 1.6 ms for grep in the first run.
These byte counts are not equivalent evidence or estimates of token savings.

## Reproduce

With the README wheels, make local and LuaRocks paths configured, run
`LCA_INDEX=1 lua5.5 evals/valkey_index.lua /absolute/path/to/valkey`
from the LCA checkout. Use the pinned revision above. The [runner](../../evals/valkey_index.lua)
checks the filtered ranges and emits JSONL. Compare the unfiltered rows
against the same expected spans separately.

Evidence in ~/.local/state/lca/experiments/c-index-1226/ includes src/
from the archived Valkey tree, code and hashes, results.jsonl and
compact/{results,installed}.jsonl. The installed rerun reproduced every
one of the 272 tool results exactly. Fixtures are from the earlier
astra63-valkey-1212/valkey checkout. The active Valkey checkout was untouched.

## Proposed live screen, pending separate registration

Use six fresh sessions. Pair normal LCA with LCA_INDEX=1, keep normal
read, grep and shell access, and never mention index in task prompts.

1. simple_prompt measures tool declaration overhead.
2. Use the original sdstrim prompt and existing hidden checks as a
   known-location control. A direct grep and no index can be appropriate.
3. Give a symptom without paths or function names. For example, ask for a
   fix when the memory-size parser accepts a unit with no digits or wraps
   on unit multiplication. Preserve the syntax and error contract of the
   memtoull fixture. Omit the original compile recipe that reveals util.c.
   Supply a generic verification wrapper and check it against original
   and repaired artifacts. Keep the independent original hidden C cases.

Freeze prompts, fixture, wrapper, graders, model, reasoning, service tier,
source, budget and arm order before launch. Audit outgoing declarations
and actual tool use independently. Require correct scoped patches and a
regression that fails on original and passes on patched source. Measure
whole-task estimated cost including cache as primary, plus elapsed time,
model calls, tools, index follow-up reads and verification. Preserve failures.
No use on the discovery task is insufficient evidence of the mechanism.

For fresh validation add a multi-file API change, a read-only lifecycle
trace with graded call edges, and a non-Valkey repository. Repeat matched
runs on unfamiliar tasks. Check large files beyond the output cap and
small files where direct reading should win. No default change from a screen.
