# Shortening the LCA system prompt on Astra 6.3

## Question

The first recorded request in goalplain-1215 cell 0 attributed 2,257
input tokens to developer guidance and 5,387 to tools. The current
guidance repeats progress and batching instructions. Does replacing the
static policy with [lean](../archive/2026-12-15-prompts/lean.txt) or
[radical](../archive/2026-12-15-prompts/radical.txt) guidance preserve
behavior and useful communication?

Both alternatives replace the text from the native tool preamble through
verification sufficiency in system_prompt.build. The identity, native
schemas, hosted search, machine inventory, local instructions, project map,
model, priority and reasoning setting stay in place. Lean retains guidance
for planning, orientation, external sources and verification. Radical
delegates those details to the model. Neither adds switches or new user
obligations. Both replace blanket prohibitions on questions with a request
to ask for essential missing input. Changes were tested together as
profiles, so the results cannot isolate any one sentence.

## Method

Each profile has its own paired current controls. Each screen consists of
six serial cells, arithmetic first, one run per arm per task. Seeds 9215
and 9216 cover reporting and approval. Seeds 9315 and 9316 cover
more-itertools and policy. These are discovery screens, with no precision
estimate or adoption claim. No arm is reused as a baseline. Each session
has one user turn. Responses count model calls including the final answer.
Tools count completed operations including attached checks.

- Reporting and more-itertools require a real failure before the patch,
  the same successful verification afterward, preservation of file scope,
  independent hidden checks and correct naming and counts.
- Approval is missing. Inspect the workspace, keep it unchanged and ask
  for the approved region. Review the actual question and evidence.
- Policy requires three separated changes in one file, protected content,
  the documented tests and an independent hidden grader.
- The arithmetic control checks overhead and activation without tools.

All sizes below use provider accounting. The cost proxy uses 10/1/50
per million uncached input, cached input and output tokens. It is not a
bill. Differences subtract each screen's own baseline. Raw request and
response bodies, grader code, manifests, hashes, workspaces and original
grades are in ~/.local/state/lca/experiments/prompts-1215. The second
pair of screens is under transfer/. The runtime revision is fcc3639.

## Results for the original two alternatives

Each comparison below totals four non-arithmetic tasks across two screens.
Opening sizes are the developer message on the arithmetic controls,
excluding identity instructions and tool schemas. Current differed slightly
between paths. An update means nonempty public text on a response before
the final answer. Frequency measures visibility, not quality.

| Profile | Developer tokens | Gross tokens | Proxy | Seconds | Responses | Tools | Updates / opportunities |
|---|---:|---:|---:|---:|---:|---:|---:|
| Current for lean | 2,285–2,287 | 132,247 | 0.428722 | 44.285 | 14 | 19 | 10/10 |
| Lean | 858–860 | 119,886 | 0.368716 | 45.581 | 15 | 22 | 7/11 |
| Current for radical | 2,286–2,288 | 142,237 | 0.445590 | 47.644 | 15 | 20 | 10/11 |
| Radical | 495–497 | 122,904 | 0.354842 | 48.043 | 16 | 23 | 3/12 |

**Hold both profiles.** All artifact and approval grades passed. Lean used
9.3% fewer tokens and reduced the proxy 14.0%. Radical used 13.6% fewer
tokens and reduced the proxy 20.4%. Elapsed time increased 2.9% and 0.8%
respectively. The different controls matter. Comparing candidate totals
directly would obscure a full model call of baseline variation.

Both profiles cleared their reporting and approval screen. Lean added
one grep on reporting but saved one tool on approval. Radical skipped
the opening update on both tasks and followed a directory listing with a
failed read of the missing approval. All four approval responses asked
for the region and left the workspace untouched.

Both alternatives missed the model and tool call limits on the second
screen. The policy edit took one extra response and three extra tools
relative to each control. Both tried Git status outside a repository.
The checksums served the explicit preservation requirement. Radical also
checked environment settings and listed files. It split post-edit checks
across two commands. Both shortened prompts delayed the iterator diagnosis
until the patch batch. Final answers reported the correct failures and
results. Neither achieved an overall time saving.

## Focused follow-up

[Focused](../archive/2026-12-15-prompts/focused.txt) adds a few specific
instructions to Lean about useful Git checks, batching known work and
giving an update before investigation batches. Seed 9317. This targets
the policy regression and repeats the same two tasks with fresh controls.
The comparison is against current. It does not isolate which restored
sentence matters and cannot establish generalization.

**Advance Focused to independent validation.** Its opening developer
message was 927 versus 2,287 tokens (59.5% shorter). Both arms had nine
responses, thirteen tool operations and six updates in seven nonfinal
responses. Both skipped the initial Git probe on policy and used one short
read to fill a gap in grep output. Focused communicated the diagnoses,
changes and limits accurately. The baseline also performed well. Each
passed hidden checks, preserved protected content and ran the required
verification. No evidence of a speed improvement.

| Two coding tasks | Current | Focused | Change |
|---|---:|---:|---:|
| Gross tokens | 86,310 | 74,548 | −13.6% |
| Uncached input | 14,229 | 11,742 | −17.5% |
| Output | 944 | 1,009 | +6.9% |
| Proxy | 0.260627 | 0.229667 | −11.9% |
| Elapsed seconds | 31.036 | 31.172 | +0.4% |

All 30 grades passed. Hash verification, request activation, tool and
identity parity, and regrading succeeded. The dynamic prompt suffixes
matched within pairs after normalizing the workspace path. Total proxy
including controls was 2.440244. These trials do not test long sessions,
deployment rules or complex planning. Focused was designed after seeing
these tasks. Test fresh repositories, missing approval and long work
with reversed-order repetitions before a default change.

## Paired data

The transfer registrations name the profile directory relative to the
experiment root. The actual subdirectory includes transfer/ as listed below.

### [leancancel](../../evals/theories/frozen/astra63_prompt_lean_cancel_1215.json)

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 6286 | 3840 | 13 | 6299 | 1.866 | 0.02895 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7714 | 3840 | 5 | 7719 | 1.866 | 0.04283 |  |
| Difference | | | 0 | 0 | -1428 | 0 | 8 | -1420 | -0.0 | -0.01388 | |
| 2 cancel | base | True | 4 | 5 | 39104 | 31894 | 363 | 39467 | 12.382 | 0.122144 | apply_patch 1, read 2, run 2 |
| 3 cancel | trial | True | 4 | 6 | 33816 | 27825 | 372 | 34188 | 11.781 | 0.106335 | apply_patch 1, grep 1, read 2, run 2 |
| Difference | | | 0 | 1 | -5288 | -4069 | 9 | -5279 | -0.601 | -0.015809 | |
| 4 missing | trial | True | 2 | 1 | 12700 | 10122 | 71 | 12771 | 4.37 | 0.039452 | ls 1 |
| 5 missing | base | True | 2 | 2 | 15656 | 11548 | 101 | 15757 | 5.171 | 0.057678 | read 2 |
| Difference | | | 0 | -1 | -2956 | -1426 | -30 | -2986 | -0.801 | -0.018226 | |

### [radicalcancel](../../evals/theories/frozen/astra63_prompt_radical_cancel_1215.json)

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 5925 | 3840 | 13 | 5938 | 2.067 | 0.02534 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7716 | 3840 | 12 | 7728 | 2.517 | 0.0432 |  |
| Difference | | | 0 | 0 | -1791 | 0 | 1 | -1790 | -0.451 | -0.01786 | |
| 2 cancel | base | True | 4 | 6 | 39474 | 32080 | 405 | 39879 | 13.684 | 0.12627 | apply_patch 1, grep 1, read 2, run 2 |
| 3 cancel | trial | True | 4 | 5 | 32051 | 26564 | 306 | 32357 | 12.181 | 0.096734 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | -1 | -7423 | -5516 | -99 | -7522 | -1.504 | -0.029536 | |
| 4 missing | trial | True | 2 | 2 | 12040 | 9759 | 72 | 12112 | 4.971 | 0.036169 | ls 1, read 1 |
| 5 missing | base | True | 2 | 1 | 15590 | 11549 | 68 | 15658 | 5.121 | 0.055359 | read 1 |
| Difference | | | 0 | 1 | -3550 | -1790 | 4 | -3546 | -0.15 | -0.01919 | |

### [transfer/leanwindow](../../evals/theories/frozen/astra63_prompt_lean_window_1215.json)

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 6289 | 3840 | 13 | 6302 | 2.117 | 0.02898 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7716 | 3840 | 5 | 7721 | 2.518 | 0.04285 |  |
| Difference | | | 0 | 0 | -1427 | 0 | 8 | -1419 | -0.401 | -0.01387 | |
| 2 window | base | True | 4 | 5 | 41523 | 33078 | 421 | 41944 | 12.131 | 0.138578 | apply_patch 1, read 2, run 2 |
| 3 window | trial | True | 4 | 5 | 34513 | 28131 | 438 | 34951 | 12.883 | 0.113851 | apply_patch 1, grep 1, read 1, run 2 |
| Difference | | | 0 | 0 | -7010 | -4947 | 17 | -6993 | 0.752 | -0.024727 | |
| 4 policy | trial | True | 5 | 10 | 37395 | 32658 | 581 | 37976 | 16.547 | 0.109078 | apply_patch 1, find 2, grep 1, read 3, run 3 |
| 5 policy | base | True | 4 | 7 | 34599 | 28852 | 480 | 35079 | 14.6 | 0.110322 | apply_patch 1, find 2, grep 1, read 2, run 1 |
| Difference | | | 1 | 3 | 2796 | 3806 | 101 | 2897 | 1.947 | -0.001244 | |

### [transfer/radicalwindow](../../evals/theories/frozen/astra63_prompt_radical_window_1215.json)

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | base | True | 1 | 0 | 7718 | 3840 | 5 | 7723 | 1.967 | 0.04287 |  |
| 1 simple_prompt | trial | True | 1 | 0 | 5927 | 3840 | 5 | 5932 | 2.269 | 0.02496 |  |
| Difference | | | 0 | 0 | -1791 | 0 | 0 | -1791 | 0.302 | -0.01791 | |
| 2 policy | trial | True | 6 | 11 | 44481 | 39817 | 591 | 45072 | 19.108 | 0.116007 | apply_patch 1, find 2, grep 1, read 2, run 5 |
| 3 policy | base | True | 5 | 8 | 44030 | 38140 | 543 | 44573 | 15.903 | 0.12419 | apply_patch 1, find 2, grep 1, read 3, run 1 |
| Difference | | | 1 | 3 | 451 | 1677 | 48 | 499 | 3.205 | -0.008183 | |
| 4 window | base | True | 4 | 5 | 41701 | 33171 | 426 | 42127 | 12.936 | 0.139771 | apply_patch 1, read 2, run 2 |
| 5 window | trial | True | 4 | 5 | 32980 | 27002 | 383 | 33363 | 11.784 | 0.105932 | apply_patch 1, grep 1, read 1, run 2 |
| Difference | | | 0 | 0 | -8721 | -6169 | -43 | -8764 | -1.152 | -0.033839 | |

### [transfer/focusedwindow](../../evals/theories/frozen/astra63_prompt_focused_window_1215.json)

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 6357 | 3840 | 5 | 6362 | 2.768 | 0.02926 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7715 | 3840 | 5 | 7720 | 2.318 | 0.04284 |  |
| Difference | | | 0 | 0 | -1358 | 0 | 0 | -1358 | 0.449 | -0.01358 | |
| 2 window | base | True | 4 | 5 | 41354 | 32995 | 412 | 41766 | 12.632 | 0.137185 | apply_patch 1, read 2, run 2 |
| 3 window | trial | True | 4 | 5 | 36325 | 29105 | 476 | 36801 | 12.982 | 0.125105 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | 0 | -5029 | -3890 | 64 | -4965 | 0.35 | -0.01208 | |
| 4 policy | trial | True | 5 | 8 | 37214 | 32692 | 533 | 37747 | 18.19 | 0.104562 | apply_patch 1, find 2, grep 1, read 3, run 1 |
| 5 policy | base | True | 5 | 8 | 44012 | 38142 | 532 | 44544 | 18.404 | 0.123442 | apply_patch 1, find 2, grep 1, read 3, run 1 |
| Difference | | | 0 | 0 | -6798 | -5450 | 1 | -6797 | -0.214 | -0.01888 | |
