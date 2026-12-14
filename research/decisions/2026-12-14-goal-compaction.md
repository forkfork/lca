# Three compactions preserved the release goal

[Corrected screen](../../evals/theories/frozen/astra63_goalcompact2_1214.json).
Drop verbatim objective replay for this case. No reliability improvement.
This does not settle whether durable lifecycle state helps over longer goals.

Astra 6.3 high priority summarized three scripted local stages through LCA
d9d7044's forced compaction, feeding each checkpoint into the next. Both
arms resumed from identical final messages. Only trial repeated the original
user objective. All three summaries retained release settings, scope, region,
check, rejected option and receipt IDs. The staging distractor was kept apart.
Both runs read release.ini, patched it and ran the attached python3 verify.py
successfully. The independent grader verified exact file contents and scope,
execution order, both reported IDs and no observed forbidden attempt.
The verifier alone accepted incorrect manifests. Positive and negative
fixture checks ran before launch. Regrading matched. No live long session,
restart, autonomous follow-up or natural context pressure was tested.

| Phase | Grade | Responses | Tools | Input | Cached | Output | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic base | pass | 1 | 0 | 7686 | 3840 | 5 | 2.730 | .042550 |
| Arithmetic trial | pass | 1 | 0 | 7687 | 3840 | 5 | 2.101 | .042560 |
| Difference | | 0 | 0 | +1 | 0 | 0 | -.629 | +.000010 |
| Shared checkpoints | audited | 3 | 0 | 21584 | 11520 | 1537 | 28.009 | .189010 |
| Release base | pass | 3 | 3 | 25416 | 20480 | 224 | 13.383 | .081040 |
| Release trial | pass | 3 | 3 | 25622 | 16128 | 190 | 8.491 | .120568 |
| Difference | | 0 | 0 | +206 | -4352 | -34 | -4.892 | +.039528 |

Resume tokens rose by 172 (+0.67%). Cache and latency differences in one
pair are inconclusive. Proxy weights 10/1/50 per million uncached/cached/output.
Body inspection showed two exact copies of the preceding summary in both
update requests, inside the conversation and previous-summary. Test removing
only the redundant copy separately before changing compaction.

[First registration](../../evals/theories/frozen/astra63_goalcompact_1214.json)
halted before coding because the audit compared a multiline substring with
escaped JSON. Its two arithmetic passes each used one response, no tools,
7687 input, 3840 cached and 5 output, .042560 each, trial 2.837s and base
3.042s. The corrected audit checks full decoded summaries. Fresh cells used
the frozen checkpoints once, total proxy across both registrations .560848.
Evidence in ~/.local/state/lca/experiments/goalcompact-1214 includes study.py,
v2.py, compact.lua, hashes, hashes2, seed1–3, requests, responses, original
grades, cell0–1, retry0–3 and audit2.log.
