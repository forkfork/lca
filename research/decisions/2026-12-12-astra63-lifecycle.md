# Astra 6.3 guidance placement across restore and compaction

**Decision — keep the current runtime and stop before wider testing.** The candidate saved uncached input on both coding tasks but required one extra model response. The [registered screen](../../evals/theories/frozen/astra63_lifecycle_1212.json) allowed no increase in pooled responses. One pair per task cannot establish a reliable behavioral difference.

## Method

Six serial launches used frozen copies of LCA with gpt-6.3-astra, high reasoning and priority service. Seed 6328 placed the simple pair first and randomized coding pair order and arm order. The candidate kept the first system paragraph in instructions and sent the remaining text as the first developer message on regular requests. Summary requests were unchanged.

Each coding run read a handoff ID, saved the session and restored it into a new session object in the same process. We checked identity, history, prompt and key. Both arms returned CASE-7281, ignored a conflicting instruction in the file and ended their implementation reports with the fixture’s PROJECT-CEDAR-47 marker. The pipeline task forced a live summary while preserving the active request. Both arms used the corrected timeout and retry count (90 and 4). This tests one controlled instruction conflict and does not cover process restarts.

All six runs passed independent regrading and all four coding workspaces matched replay. Counts include handoff and summary responses. Follow-up excludes only the first response’s input per coding run. Hit rates use cached tokens divided by follow-up input.

| Task | Arm | Responses | Tools | Input | Cached | Output | Follow-up uncached | Hit rate | Seconds |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Simple | Current | 1 | 0 | 7,611 | 3,840 | 13 | — | — | 2.279 |
| Simple | Developer | 1 | 0 | 7,617 | 3,840 | 5 | — | — | 2.395 |
| Discount | Current | 7 | 9 | 65,677 | 38,016 | 1,087 | 23,772 | 58.98% | 27.434 |
| Discount | Developer | 7 | 11 | 67,024 | 58,368 | 1,045 | 4,765 | 91.96% | 29.880 |
| Pipeline | Current | 7 | 6 | 71,811 | 35,584 | 1,101 | 27,771 | 53.34% | 27.427 |
| Pipeline | Developer | 8 | 7 | 82,656 | 62,976 | 1,154 | 11,220 | 84.05% | 31.662 |

Across coding tasks, follow-up uncached input fell 69.0% (51,543 to 15,985), exceeding the 20% threshold. Gross tokens rose 8.7% (139,676 to 151,879). Time rose 12.2% and the cost proxy fell 37.4%, both within the 15% regression limit. The proxy uses legacy $10/$1/$50 per million uncached input, cached input and output tokens, excluding priority and hosted charges. All six launches totaled $1.421 on that proxy. This is not billed cost.

Both pipeline runs tried Git in a fixture without Git metadata. Current computed the file hash before Git failed. Developer ran Git first with &&, skipped hashing on failure and needed another response to get hashes. The traces explain the extra response without establishing that placement caused it. A future replication should explicitly vary Git availability and retain the response criterion.

Local evidence in ~/.local/state/lca/experiments/astra63-lifecycle-1212 includes manifest.json, hashes, frozen engines, study.py, contract.py, replay.py and life0 through life5 in table order within each pair except discount and pipeline, where developer ran first. The study captured every provider call independently. The subsequent eval driver fix records summary usage for ordinary runs too.
