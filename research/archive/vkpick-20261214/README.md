# Model-selected project history

Frozen eval-only changes relative to the contextual Lua arm of the
[conversation study](../../decisions/2026-12-14-astra63-vkchat.md).
The patch uses zero context and requires that study's eval driver, selector
and fixtures. The smoke test runs from the experiment directory containing
the patched trial tree with Lua 5.5 and LCA dependencies.

The driver validates the historical build observation before installing
a read-only recall tool in its process. Its three titles describe one
extracted linker observation and two summaries of guidance already on disk.
Only fixed IDs resolve. No user-controlled paths are opened by recall.
The registry is process-global and each test uses a fresh process.
Do not install this patch on a shared host serving multiple sessions.

See the [experiment decision](../../decisions/2026-12-14-astra63-vkpick.md).
