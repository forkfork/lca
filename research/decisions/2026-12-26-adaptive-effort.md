# Drop the opening and post-check effort rule

[Registered screen](../../evals/theories/frozen/effort_1226.json).
Keep normal reasoning settings unchanged. The candidate missed the 10%
coding latency gate and narrowly exceeded the 10% cost allowance. No
additional paid validation of this rule is warranted from these results.

The [timing analysis](2026-12-26-natural-latency.md) showed a substantial
share of wall time in the opening and final requests. The candidate used
low effort on the first request and on the next request after an attached
check exited successfully in an otherwise successful complete tool batch.
All other requests retained high effort. It did not predict finality or
suppress verification. In both coding runs the first request chose grep
and read, both checks ran, and the last request reported the result.

| Task | Effort by request | Responses | Tools | Input | Cached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Simple | H | 1 | 0 | 7253 | 3840 | 5 | 2.843 | .038220 |
| Simple | L | 1 | 0 | 7252 | 3840 | 5 | 2.813 | .038210 |
| dkjson | HHHH | 4 | 7 | 34997 | 29117 | 646 | 16.569 | .120217 |
| dkjson | LHHL | 4 | 7 | 34732 | 25077 | 605 | 16.638 | .151877 |
| Requests | HHHHH | 5 | 7 | 43621 | 37137 | 933 | 22.277 | .148627 |
| Requests | LHHHL | 5 | 7 | 43438 | 37071 | 869 | 20.742 | .144191 |

Coding time fell 38.846 → 37.380 s (−1.466 s, −3.77%). dkjson rose
0.069 s (+0.42%) and Requests fell 1.535 s (−6.89%). Summed provider
timings for the opening requests rose 5.747 → 6.262 s and for the final
requests 7.993 → 8.197 s. The observed time gain was outside the two
phases whose effort changed. Model responses and tool counts tied.
Output fell 1579 → 1474 tokens and uncached input rose 12364 → 16022.

Coding proxy rose .268844 → .296068 (+10.13%). The first adaptive
dkjson request had zero cached tokens versus 3840 on baseline. Pricing
that difference at the registered rates accounts for .03456, larger
than the .027224 net increase. No causal attribution of cache behavior.
All six attempts totaled .641342 proxy USD at 10/1/50 per million
uncached/cached/output. Priority pricing and grader time excluded.
One pair per coding task, both baseline-first by seed. Neither the time
nor the cost difference establishes a general ranking of reasoning levels.

All 187 Python preflight tests passed. Verified mock effort transitions,
known-good and known-bad graders, and actual serialized model, priority,
reasoning, prompts and tools. All six original and independent grades
passed. Every coding regression failed before the fix and passed afterward.
Scope, hidden behavior and final verification claims checked. Frozen
prototype and grader contracts, manifest, provider requests, results,
metrics.csv and regrades live under ~/.local/state/lca/experiments/effort-1226/.
No runtime code or setting was added to the checkout.
