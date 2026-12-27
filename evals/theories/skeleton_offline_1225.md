# Whole file versus skeleton and selected bodies (offline)

Signal: lca-20261217-184616-770364-6d6cc55a.log.jsonl 1:1 read src/main.rs
during orientation, 22:2–5 explored effects with shell excerpts. Neither
proves waste. Test the whole-file counterfactual, not the recorded strategy.

Control: full source. Candidate: one signature and line range per named
function plus top-level context (Lua preamble, Python assignment names
and ranges), then one batched read of selected definitions. Count raw
UTF-8 bytes including repeated signatures. Preselect by names:
effects.render and render_{mycelium,cytoplasm,ink} for dispatch and
implementation inspection, DEFAULT_REQUEST_TIMEOUT, request_timeout,
normalize_region and endpoint_url for the multi_location_edit fixture.
Measure fallback to full read and compare selected ranges alone.

Advance to live design if each saves >=30% vs whole (margin for another
round trip), all required source spans present verbatim, policy changes
pass existing grader, truncated evidence rejected and original fixture
fails. No model, zero spend. Freeze scripts and fixtures externally.
Oracle selection cannot establish model behaviour or net savings.
