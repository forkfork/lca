# Named Python context with matched verification

**Park as a general default.** The [registered screen](../../evals/theories/frozen/reach_1227.json) cleared the conditional efficiency gate, but the offline workload did not clear the reach gate. Keep the idea for structured tasks that supply explicit file and function references. No runtime changes.

The [previous screen](2026-12-27-named-context.md) had unequal verification. This time both arms had to run the exact same unittest command before and after fixing deliberately introduced defects in local Python standard-library copies. We changed dedent to count whitespace-only lines and filter to sort and deduplicate its results. Both prompts named subject.py, the target and test_case.py. The frozen eval runner supplied bounded source only when it could match one named top-level function in the larger files. This remains a prototype with no production file-access safeguards.

Both treatments edited the regression on request one. All four coding runs executed two patches and two tests, with exit 1 then exit 0. Independent scope, hidden behavior, patched regression and original failure grades and regrades passed, as did arithmetic, final reporting and serialized request audits. Known correct, broken and out-of-scope artifacts tested the graders. Same high reasoning, priority Astra, opposite coding orders. Baseline → excerpts, seconds including preparation, tokens input / cached / uncached / output.

| Task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 3.673 → 2.536 (−1.137) | 1 → 1 | 0 → 0 | 7250/3840/3410/5 → 7253/3840/3413/5 | .038190 → .038220 (+.000030) |
| Indentation | 15.936 → 14.596 (−1.340) | 4 → 3 | 7 → 4 | 39163/31606/7557/578 → 24456/19739/4717/448 | .136076 → .089309 (−.046767) |
| Selection | 14.389 → 12.443 (−1.946) | 4 → 3 | 6 → 4 | 35718/25882/9836/464 → 24244/19644/4600/410 | .147442 → .086144 (−.061298) |

Coding elapsed 30.325 → 27.039 s (10.84% reduction against 10% gate). Coding proxy .283518 → .175453 (38.12% reduction). All cost and time caps passed. Total $0.535381 at $10/1/50 per million uncached/cached/output, excluding priority and grading. Baseline added three and two reads respectively. Each coding treatment added two harness reads outside tool counts, taking 0.97 and 0.65 ms including extraction. Arithmetic had none. The arithmetic variation alone is close to the gain per edit. One pair per fixture does not establish a durable speedup.

## Reach

Read only the last user message at each turn start in 46 local JSONL logs. Of 106 turns (68 distinct texts), 59 used an edit tool, including 10 whose first edit path ended in .py. Zero user messages even contained .py. Neither denominator reached the 5% threshold (20% speedup at 5% reach would save roughly 1% with equal-duration turns). These historical local logs may include repeated evaluations and are not a representative population. They cannot estimate other users' workloads.

Before first edit, 54 of 59 turns used run and 45 used it multiple times. Exploratory command patterns found search commands on 51 turns and file display commands on 50, with overlap. Only five turns used native grep. Patterns count command text, not successful retrieval or redundant work. Next inspect repeated shell exploration across distinct model requests on current natural tasks before designing any more retrieval changes.

Evidence in `~/.local/state/lca/experiments/reach-1227/` includes reach.py, searches.py, shell.py, aggregate outputs, build.py, manifest, fixture copies, traces, grades and regrades. No raw user prompts copied into this report.
