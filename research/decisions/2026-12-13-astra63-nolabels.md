# Retiring per-line hashes while retaining line numbers

The [earlier trial](2026-12-12-astra63-edit-planning.md) saved input but missed its model-round gate. Its decision stands. The current native patch adapter checks textual context, and the newer prompt permits reuse of sufficient visible source. A September trace contained a pair of failed patches with four-character context at calls 2:26 and 2:27. That older trace does not establish whether the labels caused the failures.

The candidate removes generation of the four-character display tags from read and grep and retires the corresponding model and compaction guidance. The output becomes `line number: source`. Patch matching, file snapshot receipts, size limits and user controls stay unchanged. Direct consumers of the old output format must adapt and the internal read.line_tag helper is removed. Older transcripts may still contain labels.

### [Screen](../../evals/theories/frozen/astra63_plain_actions_1213.json)

All six cells passed. Both arms took nine coding responses with one induced stale rejection each. Input fell from 89,985 to 85,858 (−4.6%), tools from 12 to 11, and proxy from 0.266378 to 0.246648 (−7.4%). Time rose 28.976s → 29.956s (+3.4%). Advance to validation.

Evidence under `~/.local/state/lca/experiments/astra63-plain-1213` and `astra63-nolabels-1213` includes frozen trees based on 356c622, build.py, study.py, contract.py, per-cell raw requests, workspaces, grades and independent regrades. Candidate and control share the same GPT-6.3 Astra high priority configuration. Check labels in actual tool results. Changes subtract control. Proxy weights per million tokens are 10 uncached input, 1 cached and 50 output. Coding totals omit arithmetic. Attached counts successful patches supplying a check.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | plain | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 2.099 | 0.04273 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7716 | 3840 | 3876 | 5 | 2.118 | 0.04285 |  |
| | Change | | | 0 | 0 | 0 | 0 | -12 | 0 | -12 | 0 | -0.019 | -0.00012 |  |
| 2 | multi_location_edit | base | True | 4 | 7 | 1 | 0 | 35278 | 29056 | 6222 | 511 | 16.779 | 0.116826 | apply_patch 1, find 2, grep 1, read 2, run 1 |
| 3 | multi_location_edit | plain | True | 4 | 6 | 1 | 0 | 33566 | 28160 | 5406 | 492 | 14.347 | 0.10682 | apply_patch 1, find 2, grep 1, read 1, run 1 |
| | Change | | | 0 | -1 | 0 | 0 | -1712 | -896 | -816 | -19 | -2.432 | -0.010006 | apply_patch 0, find 0, grep 0, read -1, run 0 |
| 4 | line_inflection | plain | True | 5 | 5 | 1 | 1 | 52292 | 44288 | 8004 | 310 | 15.609 | 0.139828 | apply_patch 2, read 2, run 1 |
| 5 | line_inflection | base | True | 5 | 5 | 1 | 1 | 54707 | 45952 | 8755 | 321 | 12.197 | 0.149552 | apply_patch 2, read 2, run 1 |
| | Change | | | 0 | 0 | 0 | 0 | -2415 | -1664 | -751 | -11 | 3.412 | -0.009724 | apply_patch 0, read 0, run 0 |

### [Repeated comparison](../../evals/theories/frozen/astra63_nolabels_1213.json)

**Adopt numbered lines without hashes.** Two concurrent workers reversed the order of control and candidate on three tasks outside this screen. Each used separate workspaces and fresh sessions. All 16 cells passed grading, independent regrading and request audits. The discount, repeated-text and SQLite cancellation tasks all passed their post-edit verification. The fixed-test grader preflight included a reference implementation, broken atomicity and scope violations.

| Coding metric | Control | Numbered | Change |
|---|---:|---:|---:|
| Responses | 33 | 31 | −6.1% |
| Tools | 100 | 103 | +3 |
| Failed patches | 0 | 0 | 0 |
| Input | 466,919 | 420,899 | −9.9% |
| Cached | 377,216 | 332,544 | −44,672 |
| Uncached | 89,703 | 88,355 | −1,348 |
| Output | 12,149 | 11,158 | −991 |
| Elapsed seconds | 235.698 | 216.804 | −8.0% |
| Estimated cost | 1.881696 | 1.773994 | −5.7% |

No pair used more responses. Both SQLite pairs saved one. The first SQLite pair accounts for 41,388 of 46,020 saved input tokens, while the second saved just 119 and used more uncached input. This includes differences in model actions and does not isolate the mechanical savings from shorter labels. The one-sided 90th percentiles of candidate/control ratios were 96.28% for time and 106.80% for proxy, both within 115%. See compare.py for 10,000 bootstrap draws of whole pairs within task using seed 6941. Two repeats per task offer limited precision. These trials cover Python projects and a specific Astra configuration.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7713 | 3840 | 3873 | 5 | 2.179 | 0.04282 |  |
| 1 | simple_prompt | plain | True | 1 | 0 | 0 | 0 | 7707 | 3840 | 3867 | 5 | 2.822 | 0.04276 |  |
| | Change | | | 0 | 0 | 0 | 0 | -6 | 0 | -6 | 0 | 0.643 | -6e-05 |  |
| 2 | existing_codebase_edit | base | True | 5 | 11 | 0 | 0 | 49177 | 40192 | 8985 | 1107 | 23.822 | 0.185392 | apply_patch 3, find 2, read 5, run 1 |
| 3 | existing_codebase_edit | plain | True | 5 | 13 | 0 | 0 | 48076 | 39680 | 8396 | 1121 | 24.402 | 0.17969 | apply_patch 3, find 2, read 7, run 1 |
| | Change | | | 0 | 2 | 0 | 0 | -1101 | -512 | -589 | 14 | 0.58 | -0.005702 | apply_patch 0, find 0, read 2, run 0 |
| 4 | multifile_order_cancellation_fixed_tests | base | True | 7 | 33 | 1 | 0 | 157022 | 120960 | 36062 | 4395 | 77.269 | 0.70133 | apply_patch 10, find 2, grep 1, read 18, run 1, update_plan 1 |
| 5 | multifile_order_cancellation_fixed_tests | plain | True | 6 | 32 | 1 | 0 | 115634 | 89856 | 25778 | 3838 | 65.741 | 0.539536 | apply_patch 10, find 2, read 18, run 1, update_plan 1 |
| | Change | | | -1 | -1 | 0 | 0 | -41388 | -31104 | -10284 | -557 | -11.528 | -0.161794 | apply_patch 0, find 0, grep -1, read 0, run 0, update_plan 0 |
| 6 | repeated_text_edit | base | True | 4 | 7 | 1 | 0 | 34545 | 28544 | 6001 | 824 | 20.399 | 0.129754 | apply_patch 1, find 1, ls 1, read 2, run 2 |
| 7 | repeated_text_edit | plain | True | 4 | 7 | 1 | 0 | 33840 | 27904 | 5936 | 500 | 14.849 | 0.112264 | apply_patch 1, find 1, ls 1, read 2, run 2 |
| | Change | | | 0 | 0 | 0 | 0 | -705 | -640 | -65 | -324 | -5.55 | -0.01749 | apply_patch 0, find 0, ls 0, read 0, run 0 |
| 8 | simple_prompt | plain | True | 1 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.073 | 0.04275 |  |
| 9 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7714 | 3840 | 3874 | 5 | 2.376 | 0.04283 |  |
| | Change | | | 0 | 0 | 0 | 0 | -8 | 0 | -8 | 0 | -0.303 | -8e-05 |  |
| 10 | existing_codebase_edit | plain | True | 5 | 12 | 0 | 0 | 47680 | 39424 | 8256 | 1137 | 26.256 | 0.178834 | apply_patch 3, find 2, read 6, run 1 |
| 11 | existing_codebase_edit | base | True | 5 | 13 | 0 | 0 | 50095 | 41600 | 8495 | 1119 | 26.551 | 0.1825 | apply_patch 3, find 2, read 7, run 1 |
| | Change | | | 0 | -1 | 0 | 0 | -2415 | -2176 | -239 | 18 | -0.295 | -0.003666 | apply_patch 0, find 0, read -1, run 0 |
| 12 | multifile_order_cancellation_fixed_tests | plain | True | 7 | 32 | 0 | 0 | 141684 | 107776 | 33908 | 3767 | 66.182 | 0.635206 | apply_patch 10, find 2, read 18, run 1, update_plan 1 |
| 13 | multifile_order_cancellation_fixed_tests | base | True | 8 | 29 | 0 | 0 | 141803 | 117504 | 24299 | 4196 | 73.082 | 0.570294 | apply_patch 10, find 2, grep 1, read 14, run 1, update_plan 1 |
| | Change | | | -1 | 3 | 0 | 0 | -119 | -9728 | 9609 | -429 | -6.9 | 0.064912 | apply_patch 0, find 0, grep -1, read 4, run 0, update_plan 0 |
| 14 | repeated_text_edit | plain | True | 4 | 7 | 1 | 0 | 33985 | 27904 | 6081 | 795 | 19.374 | 0.128464 | apply_patch 1, find 1, ls 1, read 2, run 2 |
| 15 | repeated_text_edit | base | True | 4 | 7 | 1 | 0 | 34277 | 28416 | 5861 | 508 | 14.575 | 0.112426 | apply_patch 1, ls 2, read 2, run 2 |
| | Change | | | 0 | 0 | 0 | 0 | -292 | -512 | 220 | 287 | 4.799 | 0.016038 | apply_patch 0, find 1, ls -1, read 0, run 0 |
