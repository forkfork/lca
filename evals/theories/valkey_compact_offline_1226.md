# Compact fallback for long C outlines, offline

Follow-up to valkey_index_offline_1226. Unfiltered outlines missed 3/12
known targets under the byte cap. Same signal, fixture, queries and
grader. Compare frozen first outputs with a fallback to range + name for
unfiltered C outlines exceeding 6000 bytes. Keep full signatures for
filters. Primary: distinct targets visible before filtering. Require at
least 11/12, all 12 correct after filtering, no errors or responses over
6100 bytes, and unchanged small outputs. Losing signatures on large
outlines is acceptable only with these gains. Retain for further validation
only. This is a diagnosis on reused files, no live calls or spend.
