# Task-named Python context on the first request

In nested-1227 cells 2 and 5, the first two requests inspected files before either edit. [Earlier default focused reads](2026-12-26-natural-focus.md) never activated, and an [index preload](2026-12-13-astra63-rounds.md) was reread. [Anthropic's context engineering discussion](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents) suggests combining up-front retrieval with model-directed exploration. Here the experiment supplies edit-ready source for explicitly named paths and leaves all tools available.

The isolated Python eval runner scans at most two named Python files under 64 KiB each in controlled fixtures. It includes files of at most 1,600 characters in full. For larger files it looks for a single top-level function named in the prompt, including its directly referenced local functions and imports (all imports for small import lists). It discards context exceeding 5,200 bytes. The current excerpts follow the unchanged task as labeled data. This is an eval prototype. Automatic file access, untrusted content, stale context, parser failures and workspace boundaries need separate review before any runtime use.

## First screen

[Registration](../../evals/theories/frozen/brief_1227.json). Both treatment cells edited the test on request one. All six live grades, independent regrades and protocol checks passed. All coding runs demonstrated failure then success with the requested command. Coding elapsed including measured preparation fell 41.193 → 29.724 s (27.84%), model calls 9 → 6 and proxy $0.274739 → $0.219192 (20.22%). All gates passed. Advance to a fresh screen only. Both controls happened to run first.

Baseline → excerpts. Seconds include preparation rounded to milliseconds. Tokens are input / cached / uncached / output. Tools exclude harness reads.

| Task | Seconds (delta) | Calls | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 3.053 → 2.933 (−0.120) | 1 → 1 | 0 → 0 | 7250/3840/3410/5 → 7251/3840/3411/5 | .038190 → .038200 (+.000010) |
| Click | 18.022 → 12.491 (−5.531) | 4 → 3 | 7 → 4 | 34724/28940/5784/673 → 24838/19939/4899/487 | .120430 → .093279 (−.027151) |
| Requests | 23.171 → 17.233 (−5.938) | 5 → 3 | 7 → 4 | 44156/37489/6667/1003 → 29282/22173/7109/653 | .154309 → .125913 (−.028396) |

Each coding run used two patches and two runs. Click baseline also used two greps and one read, Requests one grep and two reads. Treatments added two harness reads each (0.90 and 2.27 ms for retrieval). No arithmetic reads. Total proxy $0.570321. Preparation excludes writing diagnostic files. Single pairs cannot establish repeatability.

## Fresh screen — withhold adoption

[Registration](../../evals/theories/frozen/brief_fresh_1227.json). Unchanged retrieval, coding treatments first to counterbalance earlier order. All six cells passed protocol, grade and regrade. Coding elapsed fell 35.241 → 33.048 s (6.22%), missing the registered 10% threshold. Calls fell 8 → 7 and coding proxy $0.258577 → $0.219762 (15.01%). No per-task veto. Keep separate from the first screen.

| Task | Seconds (delta) | Calls | Tools | Tokens | Proxy USD (delta) |
|---|---|---|---|---|---|
| Arithmetic | 2.499 → 3.370 (+0.871) | 1 → 1 | 0 → 0 | 7252/3840/3412/5 → 7252/3840/3412/5 | .038210 → .038210 (0) |
| Parcel | 18.000 → 17.981 (−0.019) | 4 → 4 | 7 → 6 | 33835/28297/5538/716 → 33909/28369/5540/663 | .119477 → .116919 (−.002558) |
| PATH | 17.241 → 15.067 (−2.174) | 4 → 3 | 6 → 3 | 38184/31110/7074/745 → 25204/20283/4921/667 | .139100 → .102843 (−.036257) |

Parcel named only the test. Both arms read the two implementation modules on request one. One harness read (0.07 ms) replaced one model-directed test read. Both ran two patches and two checks. PATH supplied the named function and test (two reads, 4.10 ms). Both arms applied two patches. Treatment edited immediately and ran the requested test suite once. Baseline also read both files and ran the suite before the fix. Independent grading confirmed both regressions against original code. The missing live failure check confounds time and cost comparisons. No arithmetic reads. Total proxy $0.554759.

All three named implementation tasks across the screens began editing immediately with excerpts. The test-only case did not. This is exploratory evidence for a narrower follow-up. Drop generic file preloading. Before considering a default, register a repeated test restricted to explicitly named implementations with equivalent verification, fresh repositories, ambiguous references and safety checks. No runtime changes.

Both screens used priority Astra high. Proxy USD uses $10/1/50 per million uncached/cached/output tokens, excluding priority and grading. Frozen sources, manifests, mock runs, grader controls, provider payloads, traces and regrades are under `~/.local/state/lca/experiments/brief-1227/` and `~/.local/state/lca/experiments/brief-fresh-1227/`.
