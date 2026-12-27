# Advance focused reads to natural-use validation

[Registration](../../evals/theories/frozen/focus_dependencies_1226.json).
This six-session matched screen passed its gates. Keep the default unchanged.
It measures what happens after a default read. It cannot estimate how often
the agent would choose that read without prompting.

## Design and checks

The [previous screen](2026-12-26-named-read.md) had a different opening
search in one pair. Here, identical instructions in both arms requested
two path-only reads in the first batch, implementation and test. Only
LCA_NAMED_READ differed. The frozen prototype returns a uniquely named
top-level Python function and two lines either side on a default read
of a large file, with a marker explaining how to request another slice.

Two fresh tasks used isolated local package copies from Click 8.1.8 and
Requests 2.32.5. The fixtures were package trees with a new test module,
not full upstream repositories. The prompt and native tools matched
within each pair. Audits checked model, reasoning, priority, opening tool
arguments and serialized focus markers. GPT-6.3 Astra high, one session
per cell. Original, known-correct, plausible wrong and out-of-scope
workspaces exercised each coding grader before the live run.

All six independent regrades passed. Each coding session ran the requested
unittest command before and after the fix. Tests failed on the original
and passed on the patch. Hidden checks and file scope passed. Production
module files were byte-identical within each pair. Upstream integration
suites were outside scope.

## Results

| Task | Focus | Responses | Tools | Input | Cached | Uncached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Simple | off | 1 | 0 | 7252 | 3840 | 3412 | 5 | 4.077 | .038210 |
| Simple | on | 1 | 0 | 7253 | 3840 | 3413 | 5 | 2.328 | .038220 |
| Click | off | 5 | 8 | 47626 | 40585 | 7041 | 659 | 18.876 | .143945 |
| Click | on | 4 | 7 | 33930 | 24411 | 9519 | 618 | 14.495 | .150501 |
| Requests | off | 5 | 7 | 49543 | 41524 | 8019 | 841 | 19.895 | .163764 |
| Requests | on | 5 | 7 | 44076 | 37449 | 6627 | 922 | 21.137 | .149819 |

Coding input fell 97,169 → 78,006 (−19,163, −19.72%, gate 10%).
Responses fell 10 → 9 and tools 15 → 14. Time fell 38.771 → 35.632 s
(−8.10%). Proxy fell .307709 → .300320 (−2.40%). Both pooled measures
were within 10% tolerance. Uncached input increased 15,060 → 16,146
(+7.21%) and output increased 1,500 → 1,540 (+2.67%). The gross reduction
mostly removed cached input. Total proxy including simple sessions
was .684459 at 10/1/50 per million uncached/cached/output. Priority
pricing and grading excluded. Actual billing unknown.

- Click cells 2–3. The first implementation read fell 5,801 → 843 bytes.
  Focus returned join_options at the end of the file. The agent searched
  for term_len and split_opt to recover the missing import. Control searched
  the package and read another slice. Input −28.76%, time −23.21%, cost
  +4.55% due to more uncached input, within the 20% individual limit.
- Requests cells 4–5. The first implementation read fell 5,271 → 885 bytes.
  Both followed up on the adjacent content-type parser. Focus needed 36
  lines instead of 84. Input −11.03%, time +6.24%, cost −8.52%. No
  inference round trip saved. Both fixes handled the parser's boolean
  sentinel and empty charset without discarding normal fallback behavior.

## Limits and next decision

Only two tasks with explicitly named functions and deliberately matched
openings. No claim of general speed or spend improvement. A new comparison
should remove opening instructions, include tasks requiring several helpers
and ambiguous names, measure actual activation across repeated pairs and
keep correctness, cache-adjusted cost and latency visible. No adoption.

Frozen code, source snapshots, hashes, manifest, mock requests, execution
logs, workspaces, grades and review scripts are under
~/.local/state/lca/experiments/focus-dependencies-1226/. The original
checkout and installed packages were not modified by the trial.
