# Drop automatic shell excerpt references

[Registration](../../evals/theories/repeat_offline_1225.md). The same five
logs as the outline diagnostic contributed 84,853,375 bytes of logical tool
history. The replay replaced repeated lines with references only while the
unchanged original remained visible. A compressed result never served as a
reference source. The replay froze each replacement plan at first exposure.

| Session start | Tool history B | Saved B | Reduction | Results shortened / eligible |
|---|---:|---:|---:|---:|
| Dec 17 18:46 | 43,777,794 | 1,685,441 | 3.85% | 14 / 27 |
| Dec 16 15:44 | 41,051,271 | 1,881,938 | 4.58% | 26 / 63 |
| Other three | 24,310 | 0 | 0% | 0 / 0 |
| Total | 84,853,375 | 3,567,379 | 4.20% | 40 / 90 |

The treatment saved 77,853 bytes at first exposure. Every shortened
appearance reconstructed exactly. Synthetic checks covered changed lines,
same-call exclusion, missing and corrupted sources, compaction and errors.
The two motivating calls both had matches against prior history, but 7:1
could not reference 6:1 because 6:1 itself was shortened.

Neither the 10% pooled nor 5% per large session gate passed. Drop this
implementation. Text matches across mixed shell commands do not establish
file identity, unchanged revisions or redundant reasoning. No provider calls,
billing, latency or model comprehension measurements. No production change.

Evidence: ~/.local/state/lca/experiments/repeat-1225/ contains frozen.sha256,
replay.py, check.py, verify.py, results, hits and paths and hashes for the
original logs. Reproduce there with python3 replay.py $(cat logs).
