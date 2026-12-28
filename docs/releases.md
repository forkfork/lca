# Standalone release builds

`make standalone-fetch` verifies the archives in `scripts/dependencies.json`.
`make standalone` builds for the host, smoke tests and installs. For Linux
release artifacts, run `make portable-builder` (Docker, network required),
then `make portable` (network disabled). This builds separately under
`build/standalone/portable/lca`, checks for glibc requirements above 2.36
and runs the smoke tests in Debian 12. It does not replace the host install.
The base image is pinned; apt packages are not frozen.

Publish binaries and signed updates for `linux-x86_64` and `linux-arm64` only.
Test each artifact on its target architecture before publishing. macOS is
source-only: users rebuild to update. Neither Apple Silicon nor Intel Mac
builds are required for a Linux release.

## Signed releases

Standalone builds trust `scripts/release-public.pem`. Set `LCA_UPDATE_PUBLIC_KEY`
to a different Ed25519 public PEM (checkout-relative for Docker) or an empty
string to disable updates. Keep the private key outside the checkout and
builder. Back it up encrypted offline before publishing. Distribute the first
binary through an authenticated channel; it establishes trust for later updates.

From a reviewed release checkout, use the same strictly increasing positive
sequence for both Linux targets. Never reuse a published sequence for a new build.
Example for the first Linux release on the signing host:

```sh
LCA_RELEASE_SEQUENCE=1 make portable
python3 scripts/sign-release.py build/standalone/portable/lca \
  "$HOME/.config/lca/signing/release.pem" build/standalone/release-1
lca update --check build/standalone/release-1
```

Upload only the three files from `github/` per target to a draft GitHub
Release on `forkfork/lca`. Publish as latest only after checking every target.
The [latest asset links](https://docs.github.com/en/repositories/releasing-projects-on-github/linking-to-releases)
use `lca-TARGET`, `lca-TARGET.manifest.json` and `lca-TARGET.manifest.sig`.
`lca update --check` verifies the latest bundle without installing it;
`lca update` installs it. Neither runs automatically. A missing asset fails
closed. No GitHub credential is required.

On the signing host, `python3 scripts/sign-release.py EXECUTABLE PRIVATE_KEY NEW_DIRECTORY`
runs the trusted native executable to read its metadata, then signs a manifest
with OpenSSL. Transfer the whole directory. `lca update --check DIRECTORY`
verifies the signature, target, newer sequence and executable digest without
installing. `lca update DIRECTORY` additionally runs a staged compatibility
check and atomically replaces the executable. Restart to use it. `lca rollback`
restores one previous local snapshot matching the current executable.

Use a trusted, user-owned install directory. The rollback snapshot is local
state, not a separately signed release. Sequence checks compare to the running
release, not a persistent high-water mark. There is no automatic key rotation.
`python3 tests/release.py`
uses temporary keys and disposable binaries; do not run concurrent builds in
the same output directory.
