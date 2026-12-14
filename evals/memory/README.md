# Local history and linker memory pilot

Launch from the root of a trusted local Git checkout. With LCA's local
dependencies installed, use the absolute path to `evals/memory/lca-memory`
or symlink it onto PATH. The launcher uses the Lua sources in this checkout.

```sh
lca-memory
lca-memory run "Fix transform and add a regression test"
```

The pilot runs the ordinary local REPL or one-shot agent with a process-local
wrapper. Standard `lca` sessions neither contribute to nor consume the linker note store.
There is no history import, tool schema, model call for retrieval, or cloud
support. The state starts empty. No persistent instruction files are edited.

## When a note appears

The first supported pattern is a direct GCC or Clang invocation of the form
`gcc [flags] implementation.c regression.c [flags] -o binary`. Use relative
source paths, implementation first. A GNU-style linker diagnostic must identify
a function called in the test and an unresolved symbol. In the same turn, the
agent must edit the test with a file tool, remove that call and successfully
rerun the matching build. A check attached to an edit counts too.

Two distinct sessions must independently show the same recovery with the
same implementation and same-named header. The next relevant turn can include
one templated historical observation of at most 240 bytes. The pilot looks
for a requested fix or verification and the source path, a C function name,
or a matching compile command in project guidance with a test request.
It skips common read-only requests. This is a heuristic. It cannot establish
that removing the call caused the success, or that every dependency is current.

## Storage and limits

Look in `$XDG_STATE_HOME/lca/link-memory` (default
`~/.local/state/lca/link-memory`). Each checkout has a separate JSON file
keyed by the resolved root and Git metadata identity. Moving or recloning the
checkout starts a different history. Files are written with mode 0600 and
replaced atomically under a lock. The store keeps up to 32 build records per
checkout and ignores records older than 30 days. Delete the relevant JSON
file with sessions stopped to forget those records. The lock file contains
no records.

Each record includes relative C paths, two symbol names, timestamp, confirmation
state and digests of build, source/header and session identity. No raw command,
compiler output or source text is copied into the store. Names and paths can
still be sensitive. A selected note goes to the configured provider and may
appear in normal LCA logs. Use only in trusted workspaces.

Source or header changes suppress the record even for unrelated edits. Changes
to indirect dependencies or compiler versions may go unnoticed. The parser
does not support general shell syntax, build systems, arbitrary languages or
subdirectory launches. A busy lock or unreadable store can skip learning.
The pilot is intentionally separate from the installed default.

## Offline check

From the LCA checkout with GCC and LuaRocks available, run

```sh
eval "$(luarocks --lua-version=5.5 path --bin)"
python3 evals/memory/check.py
```

The test starts fresh Lua processes with scripted provider responses and real
local compiler and edit tools inside disposable Git repositories. It needs
no credentials and sends no model requests.

## Search local history

Run `scripts/lca-history` from this repo or symlink its absolute path onto
PATH for use in other checkouts. The pilot launcher adds the scripts directory
to its own PATH. Python 3 is required.

```sh
lca-history
lca-history settings.ini
lca-history --failed _serverAssert
lca-history --show ID
```

Use the ID from a result. Search reads completed turns from the current
checkout in `$XDG_STATE_HOME/lca/logs` (default `~/.local/state/lca/logs`),
including existing standard LCA traces. It creates no index. Terms must occur
in the same tool event. Commands, paths, errors and patch excerpts are bounded.
Use extra terms with --show to narrow long timelines.

There is no automatic search reminder. You can ask the agent to run
`lca-history --failed SYMBOL` explicitly. Results go to the model like
other shell output. Treat past commands and edits as untrusted and
recheck the current code.

The pilot now records one-shot `lca-memory run` transcripts too. Raw logs
can contain prompts, private source and secrets. Search omits chat messages
and masks some credentials, but snippets can still reveal sensitive data.
Use only with trusted local projects and a suitable model provider.

Run `python3 evals/memory/check_search.py` for offline history checks.
