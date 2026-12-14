# Local goals on Valkey

[Registered head-to-head](../../evals/theories/frozen/astra63_goalvk2_1214.json).
Astra 6.3 high priority, LCA d9d7044 with the eval-only status protocol,
Codex CLI 0.177.3 via app-server. Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753.
Fresh local full-access checkouts, no cloud, three turns maximum.
Arithmetic used ordinary sessions. Coding used Codex thread/goal/set with
user origin and the LCA pilot with git diff --check as its required final
command. LCA uses an assistant status line and a synthetic continuation.
The scripts never supplied grader output to either model. The engines
retain different tool schemas, system instructions and startup overhead.

## Staged memtoull repair

Both agents diagnosed in turn one and continued automatically. Codex
started both turns without a turn/start request. LCA emitted continue
and later complete. Each ran the regression on the original, fixed the
source and verified again. The external grader independently compiled
the regression on both versions, checked allowed file changes and ran
hidden C cases. Neither task requires a full Valkey build.

| Stage | Engine | Responses | Input | Cached | Output |
|---|---|---:|---:|---:|---:|
| Diagnosis | Codex | 5 | 93,788 | 72,064 | 476 |
| Diagnosis | LCA | 3 | 31,726 | 22,528 | 353 |
| Repair | Codex | 8 | 217,342 | 210,688 | 1,648 |
| Repair | LCA | 5 | 65,959 | 63,104 | 1,327 |

Codex inspected test and style guidance, ran a diff check during diagnosis
and reread implementation context on resumption. LCA searched and read a
narrower source range, then read the header on resumption. It attached the
failing and passing compile commands to the two edits. Codex had eight shell
actions and three file changes. LCA used three greps, one find, two reads,
two patches and four shell actions including attached checks. A tool action
can contain several commands. The comparison measures the entire harness.
It cannot isolate goal overhead or establish equivalent long-term reliability.

## Environment failure

[Initial registration](../../evals/theories/frozen/astra63_goalvk_1214.json)
stopped during the first Codex coding run. Bubblewrap could not create
a user namespace. No paired result. Both arithmetic controls passed.
Codex used 12,520 input (10,752 cached), 5 output, 5.109s, .028682 proxy.
LCA used 7,712 input (3,840 cached), 5 output, 2.217s, .042810 proxy.
Both used one response and zero tools. The interrupted sdstrim attempt
reported seven usage increases, 116,992 input (99,840 cached), 968 output,
five completed tool items and at least 29.2s of events. Its last observed
proxy was .319760. Final usage and elapsed time are unknown. The fresh
comparison uses the same local execution permissions as prior engine evals.
Evidence under ~/.local/state/lca/experiments/goalvk-1214 and goalvk2-1214
includes client.py, study.py, hashes, manifests, RPC logs and per-cell traces.

## Matched results and decision

Both engines completed both goals without intervention. Both passed every
independent grade and ran git diff --check last. Regrades matched. On sdstrim,
both completed in one turn without a continuation. Codex used ten shell actions
and three file changes. LCA used two greps, three reads, three patches and five
shell actions. The Codex goal dispatcher started both coding tasks itself.
The registered gate earns fresh validation on longer unfamiliar tasks with
reversed order and repetitions. Keep the feature experimental. The explicitly
staged diagnosis tests dispatch, not how often goals help in everyday use.

Changes are LCA minus Codex. Responses are distinct increasing Codex usage
totals or recorded LCA requests. Gross counts all input plus output including
cache hits. Proxy uses 10/1/50 per million uncached input, cached input and
output, not billing. Time includes engine startup and shutdown. Codex was
audited via app-server configuration and events, LCA via serialized requests.
The coding totals exclude arithmetic and the aborted first registration.

| Task | Engine | Turns | Responses | Tools | Input | Cached | Output | Gross | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| simple_prompt | codex | 1 | 1 | 0 | 12236 | 10752 | 5 | 12241 | 5.049 | 0.025842 |
| simple_prompt | lca | 1 | 1 | 0 | 7714 | 3840 | 5 | 7719 | 3.168 | 0.04283 |
| Change |  | 0 | 0 | 0 | -4522 | -6912 | 0 | -4522 | -1.881 | 0.016988 |
| valkey_util | codex | 2 | 13 | 11 | 311130 | 282752 | 2124 | 313254 | 56.198 | 0.672732 |
| valkey_util | lca | 2 | 8 | 12 | 97685 | 85632 | 1680 | 99365 | 42.379 | 0.290162 |
| Change |  | 0 | -5 | 1 | -213445 | -197120 | -444 | -213889 | -13.819 | -0.38257 |
| valkey_sds | codex | 1 | 11 | 13 | 248563 | 224256 | 2021 | 250584 | 50.975 | 0.568376 |
| valkey_sds | lca | 1 | 7 | 13 | 96286 | 83456 | 2074 | 98360 | 47.781 | 0.315456 |
| Change |  | 0 | -4 | 0 | -152277 | -140800 | 53 | -152224 | -3.194 | -0.25292 |
| Valkey total | codex | 3 | 24 | 24 | 559693 | 507008 | 4145 | 563838 | 107.173 | 1.241108 |
| Valkey total | lca | 3 | 15 | 25 | 193971 | 169088 | 3754 | 197725 | 90.16 | 0.605618 |
| Change |  | 0 | -9 | 1 | -365722 | -337920 | -391 | -366113 | -17.013 | -0.63549 |

Compared with Codex, LCA used 64.9% fewer gross tokens and 37.5% fewer
responses. Uncached input was 24,883 versus 52,685. Estimated cost fell
51.2% and wall time 15.9%. Most of the gross gap came from cached input.
One pair per task gives no useful estimate of variability. The harnesses
had similar tool counts and spent different numbers of model responses
reading and acting on the results.
