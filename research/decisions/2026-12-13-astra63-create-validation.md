# Literal new-file content on Astra 6.3

[Registration](../../evals/theories/frozen/astra63_create_1213.json) · [Valkey discovery](2026-12-13-astra63-raw-creation.md)

**Decision — adopt the explicit content field for new files.** This replaces a model obligation to prefix every line. It costs one optional schema field, a decoder branch and validation of ambiguous arguments. Legacy callers retain plus-prefixed diff support. No guessing from bytes. Creation still refuses existing targets and checks syntax. Updates use the same contextual hunks. A resumed legacy call was tested at the adapter boundary, not through an end-to-end historical session.

All 16 attempts passed original grading and regrading. Four arithmetic controls used one response each with no tools. Twelve coding runs created exact bytes, updated an existing index, left other fixtures unchanged and passed python3 verify.py. All six treatments used content and all six controls used diff. No protocol failures, failed tools or new-file repairs. This cohort did not reproduce the earlier control repair and cannot establish fewer retries.

The six coding pairs used 24 model calls per arm. Tools fell from 27 to 26. Input changed from 191,660 to 191,286 tokens including 163,840 and 163,712 cached. Output fell from 1,706 to 1,555. Time rose from 65.733 to 66.418 seconds (+1.0%). Estimated cost went from $0.52734 to $0.51720 (-1.9%). All attempts including controls cost an estimated $1.21209. Estimates use $10/$1/$50 per million uncached input, cached input and generated tokens.

The one-sided 90% upper ratio estimates were 1.106 for elapsed and 1.022 for cost, below 1.20. These are percentile estimates from 10,000 paired resamples of the six coding pairs, seed 6347. Per-task elapsed and cost ratios were 0.906 and 0.953 for literal_delta, 1.185 and 1.063 for make_tabs, 0.978 and 0.935 for python_indent. The Makefile slowdown merits attention. All passed the 1.25 task guard. Two repetitions on three synthetic exact-copy tasks give limited precision. The model was explicitly asked to use apply_patch. These results say little about unconstrained tool selection, long tasks or other models.

Evidence lives under ~/.local/state/lca/experiments/astra63-create-1213/ in literal0 through literal15, with prepare.py for fixtures and grader contracts, offline.lua, raw requests, transcripts, original grades, independent regrades, metrics.py, suite.log, frozen sources, hashes and literal.json. Each block started with arithmetic, then shuffled adjacent task pairs. Graders checked known good, missing, whitespace-corrupted and out-of-scope workspaces. Activation checks examined every serialized tool declaration and creation payload.

| Cell | Task | Arm | Repairs | Errors | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | 0 | 0 | 1 | 0 | 7615 | 3840 | 5 | 2.302 | 0.04184 |  |
| 1 | simple_prompt | literal | 0 | 0 | 1 | 0 | 7624 | 3840 | 5 | 1.881 | 0.04193 |  |
| | | Change | 0 | 0 | 0 | 0 | 9 | 0 | 0 | -0.421 | 9e-05 | |
| 2 | literal_delta | base | 0 | 0 | 4 | 5 | 32258 | 27520 | 375 | 11.462 | 0.09365 | apply_patch 2, read 2, run 1 |
| 3 | literal_delta | literal | 0 | 0 | 4 | 5 | 32279 | 27392 | 344 | 12.668 | 0.093462 | apply_patch 2, read 2, run 1 |
| | | Change | 0 | 0 | 0 | 0 | 21 | -128 | -31 | 1.206 | -0.000188 | |
| 4 | make_tabs | base | 0 | 0 | 4 | 4 | 31563 | 27136 | 191 | 10.081 | 0.080956 | apply_patch 2, read 1, run 1 |
| 5 | make_tabs | literal | 0 | 0 | 4 | 5 | 32215 | 27520 | 332 | 11.995 | 0.09107 | apply_patch 2, read 2, run 1 |
| | | Change | 0 | 0 | 0 | 1 | 652 | 384 | 141 | 1.914 | 0.010114 | |
| 6 | python_indent | literal | 0 | 0 | 4 | 4 | 31776 | 27264 | 244 | 10.585 | 0.084584 | apply_patch 2, read 1, run 1 |
| 7 | python_indent | base | 0 | 0 | 4 | 5 | 32383 | 27392 | 378 | 11.43 | 0.096202 | apply_patch 2, read 2, run 1 |
| | | Change | 0 | 0 | 0 | -1 | -607 | -128 | -134 | -0.845 | -0.011618 | |
| 8 | simple_prompt | base | 0 | 0 | 1 | 0 | 7613 | 3840 | 5 | 2.314 | 0.04182 |  |
| 9 | simple_prompt | literal | 0 | 0 | 1 | 0 | 7627 | 3840 | 5 | 1.702 | 0.04196 |  |
| | | Change | 0 | 0 | 0 | 0 | 14 | 0 | 0 | -0.612 | 0.00014 | |
| 10 | literal_delta | literal | 0 | 0 | 4 | 4 | 31716 | 27264 | 223 | 9.79 | 0.082934 | apply_patch 2, read 1, run 1 |
| 11 | literal_delta | base | 0 | 0 | 4 | 5 | 32214 | 27520 | 341 | 13.33 | 0.09151 | apply_patch 2, read 2, run 1 |
| | | Change | 0 | 0 | 0 | -1 | -498 | -256 | -118 | -3.54 | -0.008576 | |
| 12 | python_indent | base | 0 | 0 | 4 | 4 | 31695 | 27136 | 224 | 10.505 | 0.083926 | apply_patch 2, read 1, run 1 |
| 13 | python_indent | literal | 0 | 0 | 4 | 4 | 31713 | 27136 | 220 | 10.861 | 0.083906 | apply_patch 2, read 1, run 1 |
| | | Change | 0 | 0 | 0 | 0 | 18 | 0 | -4 | 0.356 | -2e-05 | |
| 14 | make_tabs | base | 0 | 0 | 4 | 4 | 31547 | 27136 | 197 | 8.925 | 0.081096 | apply_patch 2, read 1, run 1 |
| 15 | make_tabs | literal | 0 | 0 | 4 | 4 | 31587 | 27136 | 192 | 10.519 | 0.081246 | apply_patch 2, read 1, run 1 |
| | | Change | 0 | 0 | 0 | 0 | 40 | 0 | -5 | 1.594 | 0.00015 | |
