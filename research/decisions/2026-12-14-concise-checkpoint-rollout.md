# Provisional rollout of concise checkpoint updates

The maintainer chose to enable the [tested patch](../archive/2026-12-14-tool-output-checkpoints.patch)
for daily use while validation continues. This overrides the earlier hold
for this change only. The original experiment decisions and acceptance
criteria remain unchanged.

The first checkpoint keeps its existing prompt. When updating a checkpoint,
LCA uses the concise prompt if the messages being summarized include at
least 8,192 bytes of tool result text. The 350-word target yields to
completeness. The trigger adds no request and requires no configuration.

The [verification comparison](2026-12-14-tool-output-checkpoints.md)
missed the registered confidence bound (1.209 against 1.10). The later
[deferred implementation](2026-12-14-deferred-implementation.md) and
[revised API](2026-12-14-revised-api.md) screens preserved tested behavior
and reduced elapsed time. Those small samples do not establish reliability
on long sessions.

For follow-up, inspect long sessions where the first actions after an
update contradict a correction, omit an obligation or repeat finished work.
Check the summary against the preceding messages and subsequent tool
results before attributing a failure. If the concise prompt drops material
requirements, restore the prior update prompt and retain the trace for
regression testing.
