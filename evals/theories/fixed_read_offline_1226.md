# Paired replay of identical opening reads

Signal: named-read-1226/cell-{2,3,4,5}/transcript.log.jsonl 1:1. Different
first calls on the metrics task confounded the live comparison. Replay
every actual opening read of these four coding cells with and without
the frozen named-read treatment on each original fixture. Include a
separate counterfactual default read for the non-reading metrics cell.
Do not pool this extra probe or count repeated paths as independent tasks.

Primary: is the entire named function visible in one response, verified
against independent frozen line spans 63–104 and 421–443 and original
source text? Also require all changed original lines and insertion sites
from each saved patch visible in the treatment, <= baseline total output
bytes, identical explicit and unrelated reads. Verify a negative grader
case with one missing target line. No inference, no cost or latency claim.
Only advance to fresh matched validation if all conditions pass. Preserve
replays and hashes alongside frozen evidence outside the checkout.
