# Revised API requirements across two checkpoint updates

[Screen registration](../../evals/theories/frozen/astra63_goalrev_1214.json)
and [tested intervention](../archive/2026-12-14-tool-output-checkpoints.patch).

In the [previous screen](2026-12-14-deferred-implementation.md), orders
cells 2 and 3 used 6,859 and 1,527 update output tokens. Both tasks reused
histories. This screen asks whether a later user correction survives two
summary updates on independent projects with the original constraints intact.

## Method

Each pair starts with one shared first summary of an API request and source
review. A user correction precedes the first update. A second update covers
further source, real baseline test output and approval to implement.
The review messages are scripted using upstream files. The summary,
implementation, tool use and verification are live. Both arms use the
d9d7044 pilot with Astra 6.3, high effort, priority. Only the candidate
changes the update prompt at 8,192 tool bytes.

- [Click 8.1.8](https://github.com/pallets/click/tree/934813e4d421071a1b3db3973c02fe2721359a6e)
  uses 32,023 and 22,674 tool bytes. Return a tuple of original matches,
  deduplicate exact spellings only, preserve order, normalize before case
  folding and respect case sensitivity. Run types and options tests.
- [Packaging 24.2](https://github.com/pypa/packaging/tree/d8e3b31b734926ebbcaff654279f6855a73e052f)
  uses 34,726 and 42,498 tool bytes. Require equal epochs and default to
  three release components, while retaining zero padding, suffix handling,
  explicit depths, accepted input types and error behavior. Run version tests.

Independent grading checks scope, hidden behavior, upstream suites, patch use,
the exact post-edit verification command and reported test count. Preflight
checked reference behavior, stale return type or depth, extra files and
missing verification. Seed 7812 put the candidate first on Click and second
on Packaging. The first checkpoints are accounted separately. The cost
proxy uses 10/1/50 per million uncached input, cached input and output tokens.

Frozen inputs, graders, raw requests, responses, grades and workspaces live
under ~/.local/state/lca/experiments/goalrev-1214. The hashes file digest is
`505c3bf8b7fb3cee1553bec4f56648123c7860a41e5ea28c09230ecbc859cc39`.

## Original screen — stopped

Click passed both arms with identical executable additions. The candidate
saved 19.031 seconds (34.5%), 4,834 gross tokens (7.6%) and 19% of the
proxy. Update output fell from 2,527 to 1,253 tokens. This is one pair.

Packaging baseline cell 4 passed independent hidden behavior, scope and the
version suite. The exact verification command exited zero. Its run result
in cell4/trace.log.jsonl was explicitly truncated at 20,000 bytes, hiding
the fresh passing count. The response correctly identified 18,060 as the
earlier baseline only. The numeric report check matched that number but
verification failed. This is a protocol failure. The registered stop rule
prevented cell 5. Frozen hashes and the five regraded rows matched.
No paired Packaging claim or promotion. Costs below include the failed cell.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.218 | 0.04282 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.367 | 0.04282 |  |
| Difference | | | 0 | 0 | 0 | 0 | 0 | 0 | -0.15 | 0.0 | |
| 2 cli | trial | True | 5 | 3 | 57210 | 29568 | 1811 | 59021 | 36.134 | 0.396538 | apply_patch 1, read 1, run 1 |
| 3 cli | base | True | 5 | 3 | 60754 | 30336 | 3101 | 63855 | 55.165 | 0.489566 | apply_patch 1, read 1, run 1 |
| Difference | | | 0 | 0 | -3544 | -768 | -1290 | -4834 | -19.031 | -0.093028 | |
| 4 pkg | base | False | 5 | 3 | 65647 | 30592 | 2844 | 68491 | 56.312 | 0.523342 | apply_patch 1, grep 1, run 1 |

Shared first checkpoints

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 cli | shared | | 1 | 0 | 9333 | 3840 | 626 | 9959 | 11.031 | 0.09007 | |
| 2 pkg | shared | | 1 | 0 | 9650 | 3840 | 574 | 10224 | 9.878 | 0.09064 | |

## Fresh screen — advance to repeated validation

The [new registration](../../evals/theories/frozen/astra63_goalclassic_1214.json)
uses pytest's classic progress display for Packaging in both arms. The same
18,060 tests produced 18,083 bytes in preflight. Its second update now
receives 40,511 tool bytes. All six cells ran fresh, with no pooling across
screens. Evidence is in ~/.local/state/lca/experiments/goalclassic-1214,
hashes file SHA-256
`9c0839ccae2368bb232c50ec6e59ef4727db424ec0a6befde6b99206e8dc0ccb`.

All requests passed the activation and protocol audit. The frozen hashes
verified and independent regrading reproduced all six live rows. Both arms
passed hidden feature checks and all 152 Click and 18,060 Packaging tests.
The summaries retained the revised contracts in both updates.

| Coding totals excluding shared checkpoints | Baseline | Concise | Change |
|---|---:|---:|---:|
| Elapsed seconds | 110.266 | 79.479 | −27.9% |
| Gross tokens | 130,161 | 121,498 | −6.7% |
| Cost proxy | 0.974810 | 0.836684 | −14.2% |
| Update output tokens | 4,827 | 2,535 | −47.5% |
| Model responses | 10 | 10 | 0 |
| Tool operations | 6 | 6 | 0 |

Click saved 32.1% and Packaging saved 24.2%. Updates took 76.587 versus
43.395 seconds. The remaining implementation and verification took 33.679
versus 36.084 seconds. Both pairs used one source lookup, one patch and
one verification per arm. Including the shared setup in each arm would
reduce the elapsed saving to 23.0%.

All screen gates passed. One paired run per project over scripted reviews
cannot establish long-session reliability or resolve the earlier confidence
bound. Keep defaults unchanged pending repeated independent validation.
Separately, evaluate keeping the tail of truncated command output using
the first screen's lost count as a regression case.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7712 | 3840 | 5 | 7717 | 2.517 | 0.04281 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7712 | 3840 | 5 | 7717 | 2.217 | 0.04281 |  |
| Difference | | | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 | 0.0 | |
| 2 cli | trial | True | 5 | 3 | 57422 | 29696 | 1829 | 59251 | 35.333 | 0.398406 | apply_patch 1, read 1, run 1 |
| 3 cli | base | True | 5 | 3 | 60300 | 31616 | 2907 | 63207 | 52.053 | 0.463806 | apply_patch 1, read 1, run 1 |
| Difference | | | 0 | 0 | -2878 | -1920 | -1078 | -3956 | -16.721 | -0.0654 | |
| 4 pkg | base | True | 5 | 3 | 63919 | 31104 | 3035 | 66954 | 58.212 | 0.511004 | apply_patch 1, read 1, run 1 |
| 5 pkg | trial | True | 5 | 3 | 60343 | 28928 | 1904 | 62247 | 44.146 | 0.438278 | apply_patch 1, grep 1, run 1 |
| Difference | | | 0 | 0 | -3576 | -2176 | -1131 | -4707 | -14.066 | -0.072726 | |

Shared first checkpoints

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 cli | shared | | 1 | 0 | 9335 | 3840 | 611 | 9946 | 11.831 | 0.08934 | |
| 2 pkg | shared | | 1 | 0 | 9656 | 3840 | 657 | 10313 | 11.53 | 0.09485 | |
