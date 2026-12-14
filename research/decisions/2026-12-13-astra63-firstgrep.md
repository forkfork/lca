# Searching for a named function first

**Advance to fresh validation.** The [registered screen](../../evals/theories/frozen/astra63_firstgrep_1213.json)
passed. No default change. In [the previous screen](2026-12-13-astra63-promote.md)
trial2–5 read the file header in response one and searched in response two.
We kept both experiment and patch reuse in both frozen drivers based on 2431928.
The only change was this sentence in the read description.

> For a named function in a known file, start with grep for its definition and likely implementation terms together, alongside independent reads.

All six runs passed independent grading. Every outgoing request had the expected
schema and model settings. Both trial searches returned the edit line in the
first response while the model also read the probe. All four coding runs
measured the original and both alternatives, edited only the winning line and
verified the checkout. No patch failed.

* Humanize took 5 → 4 responses. The control read 5,517 characters from the top
  of subject.py before searching. The trial searched for the definition and
  suffixes, returning 739 characters.
* Dasherize took 6 → 4. The control searched for string.replace after the
  initial read and needed another slice to find word.replace. The trial
  searched for replace calls and regex operations, returning 2,782 characters.

Coding totals were 11 → 8 responses (−27%), 13 → 10 tools, 111,845 → 69,733
input tokens (−38%), 14,949 → 12,901 uncached (−14%), 927 → 791 generated
(−15%), 31.821 → 27.282 seconds (−14%) and 0.292736 → 0.225392 estimated
cost (−23%). Most input savings were cached. Both prompts named the file,
function and candidate behaviors in the same Python module. One pair per task
cannot establish general savings. Next test stock LCA without the prototype
on fresh languages, including ambiguous symbols and unrelated requests.

Frozen trees, scripts, hashes, requests, responses, grades and trajectories
are in ~/.local/state/lca/experiments/astra63-firstgrep-1213/. Changes subtract
base from trial. Proxy rates are 10/1/50 per million uncached, cached and
generated tokens. Arithmetic controls are excluded from coding totals.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7835 | 3840 | 3995 | 5 | 2.03 | 0.04404 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7808 | 3840 | 3968 | 11 | 1.912 | 0.04407 |  |
| | Change | | | 0 | 0 | 0 | 0 | 27 | 0 | 27 | -6 | 0.118 | -3e-05 |  |
| 2 | probe_humanize | base | True | 5 | 6 | 1 | 0 | 50483 | 43136 | 7347 | 455 | 15.077 | 0.139356 | apply_patch 1, experiment 1, grep 1, read 2, run 1 |
| 3 | probe_humanize | trial | True | 4 | 5 | 1 | 0 | 33905 | 28416 | 5489 | 415 | 13.295 | 0.104056 | apply_patch 1, experiment 1, grep 1, read 1, run 1 |
| | Change | | | -1 | -1 | 0 | 0 | -16578 | -14720 | -1858 | -40 | -1.782 | -0.0353 | apply_patch 0, experiment 0, grep 0, read -1, run 0 |
| 4 | probe_dasherize | base | True | 6 | 7 | 1 | 0 | 61362 | 53760 | 7602 | 472 | 16.744 | 0.15338 | apply_patch 1, experiment 1, grep 1, read 3, run 1 |
| 5 | probe_dasherize | trial | True | 4 | 5 | 1 | 0 | 35828 | 28416 | 7412 | 376 | 13.987 | 0.121336 | apply_patch 1, experiment 1, grep 1, read 1, run 1 |
| | Change | | | -2 | -2 | 0 | 0 | -25534 | -25344 | -190 | -96 | -2.757 | -0.032044 | apply_patch 0, experiment 0, grep 0, read -2, run 0 |
