# Default reads never activated under natural tool choice

[Registration](../../evals/theories/frozen/natural_focus_1226.json).
**Drop automatic named reads as a default candidate for this workload.**
No production change. The [earlier matched test](2026-12-26-focus-dependencies.md)
showed a conditional benefit when the opening read was prescribed. With
no tool directions, all 16 coding sessions searched the implementation
with grep in the opening batch. Eight later read an explicit range and the
other eight never called read on the implementation. The focused branch
therefore fired in 0/8 treatment sessions. No observed difference in this
comparison is evidence of a benefit from the returned slice.

## Design

Two rounds, four coding tasks and one arithmetic control per round, two
arms per task. Randomized adjacent pairs with reversed arm order in round
two. The only switch was LCA_NAMED_READ. The candidate focuses an implicit
read of a Python or Lua file over 160 lines on one uniquely named function
of at most 150 lines, with two lines of context. Both arms retain the same
tools and system instructions. Mock requests confirmed activation on all
four targets. The eval-only Lua extension uses the final identifier of
qualified names and compiler ranges. The initial LuaSocket mock matched
both absolute and build_path. Both live arms used the word rooted instead
of absolute. These prompts favor activation by naming one target and file.

Click 8.1.8 and Requests 2.32.5 repeated the previous package tasks without
the initial read instructions. LuaSocket URL 1.0.3 and dkjson 2.10 added
empty relative directory rendering and JSON character escaping. These
are isolated package or module copies with local tests, not full upstream
suites or open-ended work. GPT-6.3 Astra high reasoning, priority tier.
Tool schemas, usage and actual serialized focus markers were audited.
Original, correct, wrong and out-of-scope examples exercised all coding
graders before launch. All 20 runs passed independent regrading, including
hidden behavior, scope, requested verification and regression tests that
fail on the original code for every coding run.

## Paired evidence

Each entry is baseline → focus enabled. Seconds exclude external grading.
Cost is a proxy at $10/$1/$50 per million uncached input, cached input and
output tokens. Priority pricing excluded. Actual billing unknown.

| Round | Task | Responses | Tools | Input | Cached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | simple_prompt | 1 → 1 | 0 → 0 | 7252 → 7252 | 3840 → 3840 | 5 → 5 | 2.447 → 4.064 | 0.03821 → 0.03821 |
| 1 | url_dir | 4 → 4 | 7 → 7 | 32782 → 32830 | 23962 → 27833 | 666 → 678 | 16.525 → 15.431 | 0.145462 → 0.111703 |
| 1 | requests_charset | 6 → 4 | 8 → 6 | 53492 → 39150 | 47279 → 31016 | 1084 → 798 | 24.980 → 19.168 | 0.163609 → 0.152256 |
| 1 | json_quote | 4 → 4 | 8 → 7 | 35808 → 35542 | 29636 → 29452 | 642 → 626 | 16.639 → 15.830 | 0.123456 → 0.121652 |
| 1 | click_options | 4 → 5 | 6 → 8 | 34372 → 43464 | 28680 → 37497 | 655 → 727 | 15.705 → 19.286 | 0.11835 → 0.133517 |
| 2 | simple_prompt | 1 → 1 | 0 → 0 | 7253 → 7252 | 3840 → 3840 | 5 → 5 | 3.734 → 2.607 | 0.03822 → 0.03821 |
| 2 | json_quote | 4 → 4 | 8 → 8 | 35769 → 35752 | 29599 → 29596 | 664 → 643 | 16.283 → 16.820 | 0.124499 → 0.123306 |
| 2 | click_options | 4 → 4 | 6 → 7 | 34030 → 35692 | 28521 → 29598 | 593 → 685 | 16.131 → 18.148 | 0.113261 → 0.124788 |
| 2 | requests_charset | 4 → 4 | 7 → 7 | 38145 → 38376 | 30299 → 30456 | 927 → 850 | 20.614 → 19.865 | 0.155109 → 0.152156 |
| 2 | url_dir | 4 → 4 | 7 → 6 | 32720 → 32583 | 27803 → 27676 | 603 → 641 | 15.343 → 15.535 | 0.107123 → 0.108796 |

Coding input fell 297,118 → 293,389 (−3,729, −1.26%). Four pairs used
less and four used more. Both the 10% input gate and the 4/8 activation
gate were missed. Responses were 34 → 33, tools 57 → 56, cache hits
245,779 → 243,124 tokens, uncached input 51,339 → 50,265 and output
5,834 → 5,648. Coding time was 142.220 → 140.083 s (−1.50%). Coding
proxy was $1.050869 → $1.028174 (−2.16%). Including the controls the
20 attempts totaled $2.231893. No aborted runs. Two repetitions per
task cannot establish equivalence or predict usage across other work.

## Follow-up read evidence

Cells 6, 7, 12 and 13 all requested dkjson.lua lines 113–147 after
grep showed 102–112 and 148–167. This filled in escapeutf8 and fsub.
All 35 lines were new. In each case that read shared response 1:2 with
a regression-test edit. A tool-count reduction would not by itself
remove a response. Across all eight implementation slices, only 37
of 260 returned numbered source lines repeated an exact earlier grep
line. Investigate genuinely sequential waits before adding more context.

Frozen engine, fixtures, hashes, orders, mock and live requests, raw
observations, trajectories, original grades and regrades are under
~/.local/state/lca/experiments/natural-focus-1226/. See measurements.csv,
analyze.py, audit_tools.py and overlap.py for the summaries.
