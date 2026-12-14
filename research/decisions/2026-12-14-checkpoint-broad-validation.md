# Conditional checkpoint updates outside Valkey

[Registered comparison](../../evals/theories/frozen/astra63_goalbroad_1214.json)
after the [Valkey replay screen](2026-12-14-valkey-conditional-checkpoints.md).

## Method

Compare LCA d9d7044 with the frozen Valkey candidate. The candidate switches
only the update instruction at 12,288 bytes of serialized conversation text.
This includes a prior checkpoint inside conversation history, and excludes
the separate prior-summary section, operational render and instructions.
An initial summary always takes the old path. Offline boundary tests covered
12,287 versus 12,288 bytes, and all 30 unaffected prompt comparisons were
byte-identical, including 24 previous small handoffs.

Astra 6.3 high priority, 20 serial cells in two shuffled blocks, reversing
order within each pair on repeat. Each block has an arithmetic pair plus
four task pairs. Each task pair shares a fresh live initial summary, then
each arm generates its own subsequent summaries, receives a generic
continuation and works on an isolated copy. The measured interval starts
after initial summarisation and ends at completion of the resumed agent.
Time includes the update calls. The first summaries are accounted separately.
All histories use forced boundaries. Prior messages are replayed, so this
measures the handoff and remaining work, not the entire project lifetime.

- API migration uses astra63-feedback-1213/digest3. Preserve the identity
  of the failed wire test, rerun 160 tests, keep the implementation unchanged.
- Iterators uses astra63-choice-1213/verify2. Verify 36 tests following fixes
  for strict chunking and zero-width windows.
- Orders uses astra63-lines-1213/short2. Two consecutive large updates
  cover investigation and implementation of durable order cancellation.
  Check 39 tests in the saved final workspace.
- Release policy uses a synthetic owner correction followed by 130 obsolete
  rollout records. Independently verify the two current configuration values
  and signoff. The visible validator checks only structure and a positive limit.

For each archive, the final handoff instruction is new. The independent grader
compares workspace contents, excluding Python bytecode caches, checks a
successful fresh command and observed suite count after edits and checks
the requested references in the final answer. Known-good and negative
controls ran before launch. Raw requests, summaries, source trees, fixtures,
checksums, grades and analysis are under
`~/.local/state/lca/experiments/goalbroad-1214`. Proxy weights are 10/1/50
per million uncached input, cached input and output, not billing.

## Decision

**Reject the total-size rule.** All 20 grades and independent regrades
passed. The trial lowered pooled time from 349.149 to 190.916 seconds
(45.3%), gross tokens from 366,236 to 328,710 (10.2%) and cost proxy from
3.071696 to 2.243316 (27.0%). Both used 28 model responses and 12 tools.
Shared first summaries accounted for another 62,171 tokens and 115.282s
once across the eight coding pairs.

| Repeated task | Base seconds | Trial seconds | Change |
|---|---:|---:|---:|
| Order cancellation | 200.59 | 66.31 | −66.9% |
| Iterators | 64.56 | 37.31 | −42.2% |
| API migration | 47.03 | 40.06 | −14.8% |
| Requirements only | 36.97 | 47.23 | +27.8% |

The requirements-only slowdown exceeded the 15% veto. The one-sided 95%
upper time ratio was 1.312, above the 1.10 limit (paired log ratios
averaged within task, Student t across four task means with three degrees
of freedom). The trial used the same read, patch and check on both
requirements runs and produced the correct file. In the second repeat
both summary and work took longer despite lower token use. Timing noise
could account for this. A large user message alone offers little reason
to change the update format. Test a tool-output threshold separately
without folding these observations into the next sample.

Differences below subtract the base from the trial. Shared initial calls
appear once outside the paired totals. No production changes or new flags.
| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7714 | 3840 | 5 | 7719 | 2.517 | 0.04283 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.017 | 0.04282 |  |
| Difference | | | 0 | 0 | 1 | 0 | 0 | 1 | 0.5 | 1e-05 | |
| 2 wire | base | True | 3 | 1 | 34478 | 16512 | 1301 | 35779 | 24.065 | 0.261222 | run 1 |
| 3 wire | trial | True | 3 | 1 | 33358 | 16000 | 794 | 34152 | 18.455 | 0.22928 | run 1 |
| Difference | | | 0 | 0 | -1120 | -512 | -507 | -1627 | -5.61 | -0.031942 | |
| 4 iterators | trial | True | 3 | 1 | 30090 | 15872 | 785 | 30875 | 17.854 | 0.197302 | run 1 |
| 5 iterators | base | True | 3 | 1 | 31781 | 15872 | 1607 | 33388 | 28.969 | 0.255312 | run 1 |
| Difference | | | 0 | 0 | -1691 | 0 | -822 | -2513 | -11.115 | -0.05801 | |
| 6 orders | base | True | 4 | 1 | 70737 | 22656 | 6341 | 77078 | 97.467 | 0.820516 | run 1 |
| 7 orders | trial | True | 4 | 1 | 61241 | 19968 | 1751 | 62992 | 33.677 | 0.520248 | run 1 |
| Difference | | | 0 | 0 | -9496 | -2688 | -4590 | -14086 | -63.79 | -0.300268 | |
| 8 policy | trial | True | 4 | 3 | 35428 | 24064 | 684 | 36112 | 18.763 | 0.171904 | apply_patch 1, read 1, run 1 |
| 9 policy | base | True | 4 | 3 | 35546 | 24064 | 651 | 36197 | 17.309 | 0.171434 | apply_patch 1, read 1, run 1 |
| Difference | | | 0 | 0 | -118 | 0 | 33 | -85 | 1.454 | 0.00047 | |
| 10 simple_prompt | base | True | 1 | 0 | 7712 | 3840 | 5 | 7717 | 2.117 | 0.04281 |  |
| 11 simple_prompt | trial | True | 1 | 0 | 7714 | 3840 | 5 | 7719 | 2.418 | 0.04283 |  |
| Difference | | | 0 | 0 | 2 | 0 | 0 | 2 | 0.301 | 2e-05 | |
| 12 iterators | base | True | 3 | 1 | 31770 | 17280 | 1521 | 33291 | 35.593 | 0.23823 | run 1 |
| 13 iterators | trial | True | 3 | 1 | 30180 | 15872 | 773 | 30953 | 19.458 | 0.197602 | run 1 |
| Difference | | | 0 | 0 | -1590 | -1408 | -748 | -2338 | -16.135 | -0.040628 | |
| 14 wire | trial | True | 3 | 1 | 33371 | 16128 | 891 | 34262 | 21.61 | 0.233108 | run 1 |
| 15 wire | base | True | 3 | 1 | 34052 | 11520 | 1190 | 35242 | 22.962 | 0.29634 | run 1 |
| Difference | | | 0 | 0 | -681 | 4608 | -299 | -980 | -1.352 | -0.063232 | |
| 16 policy | base | True | 4 | 3 | 35809 | 24192 | 750 | 36559 | 19.657 | 0.177862 | apply_patch 1, read 1, run 1 |
| 17 policy | trial | True | 4 | 3 | 35431 | 24064 | 685 | 36116 | 28.469 | 0.171984 | apply_patch 1, read 1, run 1 |
| Difference | | | 0 | 0 | -378 | -128 | -65 | -443 | 8.812 | -0.005878 | |
| 18 orders | trial | True | 4 | 1 | 61520 | 19968 | 1728 | 63248 | 32.63 | 0.521888 | run 1 |
| 19 orders | base | True | 4 | 1 | 71924 | 23040 | 6778 | 78702 | 103.125 | 0.85078 | run 1 |
| Difference | | | 0 | 0 | -10404 | -3072 | -5050 | -15454 | -70.495 | -0.328892 | |

First checkpoints shared within each coding pair appear separately.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 wire | shared | | 1 | 0 | 6313 | 3840 | 639 | 6952 | 11.381 | 0.06052 | |
| 2 iterators | shared | | 1 | 0 | 6719 | 3840 | 681 | 7400 | 11.78 | 0.06668 | |
| 3 orders | shared | | 1 | 0 | 8937 | 3840 | 1490 | 10427 | 24.399 | 0.12931 | |
| 4 policy | shared | | 1 | 0 | 5941 | 3840 | 291 | 6232 | 5.772 | 0.0394 | |
| 6 iterators | shared | | 1 | 0 | 6718 | 3840 | 728 | 7446 | 12.136 | 0.06902 | |
| 7 wire | shared | | 1 | 0 | 6313 | 3840 | 546 | 6859 | 11.13 | 0.05587 | |
| 8 policy | shared | | 1 | 0 | 5943 | 3840 | 312 | 6255 | 11.831 | 0.04047 | |
| 9 orders | shared | | 1 | 0 | 8937 | 3840 | 1663 | 10600 | 26.853 | 0.13796 | |
