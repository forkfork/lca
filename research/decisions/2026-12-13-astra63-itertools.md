# Opt-in post-edit verification on more-itertools

**Decision — ship only for one-shot tasks with an explicit command.** Use `lca run "Fix the parser" --verify 'python3 -B -m unittest -v tests.test_parser'` in a trusted workspace. The option is off by default. The command runs after each successful edit batch that contains only edits, reads or a plan update. It is visible to the model and runs on intermediate code. It shares the normal run tool, timeout, cancellation and tool budget. Callers should choose a fast, repeatable check with no destructive side effects. The mode does not guarantee that the model will never request an additional check. It does not infer permission from repository text.

## Results

All 16 attempts passed the original graders and independent workspace regrades. Four arithmetic controls each used one response and no tools. All 12 coding workspaces restored the modified source byte for byte to upstream, without other file changes. The full upstream discovery suite also ran on that unique source result with 826 tests, six skipped and no failures. The four two-stage repairs each showed a genuine intermediate WindowedTests failure followed by a pass. There were no duplicate checks on the same revision, transport errors or protocol failures.

| Six coding pairs | Production | Explicit verification | Change |
|---|---:|---:|---:|
| Model responses | 32 | 23 | −28.1% |
| Tool calls including checks | 32 | 31 | −3.1% |
| Checks | 8 | 8 | 0 |
| Input tokens | 311,264 | 222,083 | −28.7% |
| Uncached input | 52,832 | 49,283 | −6.7% |
| Generated tokens | 2,930 | 2,386 | −18.6% |
| Elapsed seconds | 95.394 | 81.037 | −15.1% |
| Estimated USD | 0.933252 | 0.784930 | −15.9% |

The candidate saved one or two responses in every pair. The second splits pair was slower by 3.038 seconds. Upper ratios were 0.933 for time and 0.921 for estimated cost against limits of 1.25. Total proxy including arithmetic was $1.887752. Most avoided input was cached. This is evidence for a narrow opt-in feature on short coding tasks. It does not isolate the effects of the command, feedback and notice separately.

Local checks covered failed edits, read-only turns, explicit run in the same batch, cancellation between edit and check, failed verification followed by successful repair, blank options, retention of failure details and unknown output. No automatic command is enabled for interactive sessions.

## Design

[Registration](../../evals/theories/frozen/astra63_itertools_1213.json) and [discovery screens](2026-12-13-astra63-feedback.md). The paired3 trace at 1:2 showed a failing check returned with the edit. This follow-up compares the complete opt-in mode directly with production. The activation is a caller-provided command plus a notice in the user message. Model output and repository instructions cannot set the option. Results include the single run tool call for each automatic execution. Tool output remains in the event stream, while model-visible feedback summarizes verbose passing unittest lines. The same check ran in both arms.

Fixture source was [more-itertools v10.6.0](https://github.com/more-itertools/more-itertools/tree/1681cea3cd8fd1bfce41ac5db3987ae919d51b84) exported without Git metadata. We seeded defects in padding short windows, splitting with zero permitted splits, and a two-stage strict-chunk and zero-width-window repair. Tests and unrelated files had to remain unchanged. The two-stage prompt required fixing strict chunking first and observing the other failure before its repair. These are controlled regressions in real source, not naturally occurring issues. The tasks restricted mutation to apply_patch and required the same command. There is no evidence here for expensive integration tests, shell edits, broad multi-file refactors or unattended execution.

Each run used GPT-6.3 Astra, priority service, high reasoning and a fresh workspace. Seed 6371 randomized adjacent pairs in two blocks with simple arithmetic first. The grader ran 36 upstream tests and a separate set of generated edge cases. Preflight accepted original working code and rejected broken, partial and out-of-scope variants. We regraded preserved artifacts independently of final claims, checked outgoing prompts and inspected check order and evidence. The check was:

```sh
python3 -B -m unittest -v tests.test_more.WindowedTests tests.test_more.ChunkedTests tests.test_more.SplitAtTests tests.test_more.PeekableTests
```

The one-sided 90% upper ratios use the 9,000th ordered estimate from 10,000 paired resamples with replacement of the six coding pairs, seed 6371. This is limited evidence with repeated task families. Cache state and service latency can change. Dollar amounts are estimates using $10/$1/$50 per million uncached input, cached input and generated tokens. Input includes cache hits. Changes subtract base from verify. Failed intermediate checks count in time, calls and tokens.

Local evidence lives under ~/.local/state/lca/experiments/astra63-itertools-1213/ with verify0 through verify15, frozen base and verify trees, fixture generator, manifest verify.json, hashes, transcripts, serialized requests, initial and repeated grades, upstream checks and analyze.py. The CLI smoke uses a fake provider with the real shell runner.

| Cell | Arm | Task | Responses | Tools | Checks | Input | Cached | Uncached | Output | Seconds | Proxy USD | Tool breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7625 | 3840 | 3785 | 5 | 1.736 | 0.04194 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7716 | 3840 | 3876 | 5 | 1.873 | 0.04285 |  |
| | | Change | 0 | 0 | 0 | 91 | 0 | 91 | 0 | 0.137 | 0.00091 | |
| 2 | verify | combined | 5 | 7 | 2 | 49218 | 40832 | 8386 | 576 | 18.725 | 0.153492 | grep 2, apply_patch 2, run 2, read 1 |
| 3 | base | combined | 7 | 8 | 2 | 70408 | 61440 | 8968 | 767 | 21.408 | 0.18947 | grep 2, update_plan 1, apply_patch 2, run 2, read 1 |
| | | Change | -2 | -1 | 0 | -21190 | -20608 | -582 | -191 | -2.683 | -0.035978 | |
| 4 | base | windows | 5 | 5 | 1 | 49629 | 41728 | 7901 | 421 | 14.095 | 0.141788 | grep 2, read 1, apply_patch 1, run 1 |
| 5 | verify | windows | 3 | 4 | 1 | 27735 | 21248 | 6487 | 312 | 9.216 | 0.101718 | grep 2, apply_patch 1, run 1 |
| | | Change | -2 | -1 | 0 | -21894 | -20480 | -1414 | -109 | -4.879 | -0.04007 | |
| 6 | base | splits | 4 | 4 | 1 | 38011 | 30848 | 7163 | 323 | 12.316 | 0.118628 | grep 2, apply_patch 1, run 1 |
| 7 | verify | splits | 3 | 4 | 1 | 28386 | 21632 | 6754 | 277 | 8.965 | 0.103022 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -9625 | -9216 | -409 | -46 | -3.351 | -0.015606 | |
| 8 | verify | simple_prompt | 1 | 0 | 0 | 7714 | 3840 | 3874 | 5 | 2.484 | 0.04283 |  |
| 9 | base | simple_prompt | 1 | 0 | 0 | 7626 | 3840 | 3786 | 5 | 2.093 | 0.04195 |  |
| | | Change | 0 | 0 | 0 | 88 | 0 | 88 | 0 | 0.391 | 0.00088 | |
| 10 | verify | splits | 3 | 4 | 1 | 28395 | 21632 | 6763 | 276 | 14.163 | 0.103062 | grep 2, apply_patch 1, run 1 |
| 11 | base | splits | 4 | 4 | 1 | 36738 | 30080 | 6658 | 332 | 11.125 | 0.11326 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -8343 | -8448 | 105 | -56 | 3.038 | -0.010198 | |
| 12 | base | combined | 7 | 6 | 2 | 68392 | 58880 | 9512 | 651 | 19.876 | 0.18655 | grep 2, apply_patch 2, run 2 |
| 13 | verify | combined | 5 | 7 | 2 | 49160 | 35840 | 13320 | 575 | 17.565 | 0.19779 | grep 2, apply_patch 2, run 2, read 1 |
| | | Change | -2 | 1 | 0 | -19232 | -23040 | 3808 | -76 | -2.311 | 0.01124 | |
| 14 | verify | windows | 4 | 5 | 1 | 39189 | 31616 | 7573 | 370 | 12.403 | 0.125846 | grep 2, read 1, apply_patch 1, run 1 |
| 15 | base | windows | 5 | 5 | 1 | 48086 | 35456 | 12630 | 436 | 16.574 | 0.183556 | grep 2, read 1, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -8897 | -3840 | -5057 | -66 | -4.171 | -0.05771 | |
