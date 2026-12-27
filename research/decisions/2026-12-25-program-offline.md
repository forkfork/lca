# Keep shell discovery for the two tested workflows

[Registration](../../evals/theories/program_offline_1225.md). Both
handwritten approaches completed each discovery query in one invocation.
Each found all three external renderer declarations with paths and line
numbers, then on a separate fixture returned the three exact policy lines.

| Query | Shell program B | Lua program B | Output B per arm | Logical file reads per arm |
|---|---:|---:|---:|---:|
| Traverse effect imports | 155 | 363 | 213 | 4 |
| Locate policy edits | 94 | 199 | 106 | 1 |

Shell used sed, sort, xargs and grep for traversal and grep for policy.
Lua iterated strings returned by read(path). The offline driver preloaded
allowlisted files. Counts above refer to selected files, not OS operations.
Both arms used the same mechanical editor outside discovery. Final files
were byte-identical. Documented unittest and all five independent grader
gates passed for both. The original failed and a known fix passed.
No production changes, API calls or spend.

Drop the proposed read/print interface for these cases. Combined program
and output rose from 568 to 881 bytes (+55%). This excludes wrappers and
tool declarations. Programs were written with fixture knowledge and rely
on specific syntax. The original trace asked for broader investigation.
This establishes neither actual model behaviour nor latency. The open
question is whether models spontaneously combine dependent lookups when
given an unfamiliar repository.

Evidence in ~/.local/state/lca/experiments/program-1225/ includes frozen
files and hashes, programs, raw results, test output and grades. To replay
copy only files listed in frozen.sha256 into a fresh directory preserving
relative paths, then run python3 bench.py there.
