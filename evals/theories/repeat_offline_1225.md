# Exact shell excerpt reuse, offline registration

Latest lca-20261217-184616-770364-6d6cc55a.log.jsonl calls 6:1 and 7:1
read overlapping Rust ranges (262–277 and 438–473). Compare actual text,
without assuming identical revisions or unnecessary work.

Replay the five frozen outline logs. Control is unchanged model_request
tool text. For successful run outputs beginning with head, sed or cat,
replace identical contiguous blocks of >=8 lines and >=400 UTF-8 bytes
with a call ID and line range. Use only earlier visible unmodified results
from different model calls. Keep headers and changed lines. Restore the
original if a reference disappears. Include reference bytes in totals.
This is an optimistic diagnostic of text reuse, not a command safety rule.

Primary metric: summed logical tool history bytes saved across all requests.
Advance to live design only if >=10% pooled and >=5% in each of the two
largest sessions, enough headroom for retrieval overhead. Require exact
round trips, no missing references, no changes to errors. Test changed
lines, compaction, same-call exclusion and corrupted references offline.
No model calls, zero spend. Preserve code, hashes and per-log counts
outside checkout. No claim about comprehension, tokens or cache behavior.
