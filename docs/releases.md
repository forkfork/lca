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
On the signing host, commit and push `main`, then tag that commit locally.
Use the next unused version and sequence (examples below). Both builds use
the tag at HEAD. Set a common build timestamp for both machines:

```sh
git tag v0.1.21
export LCA_RELEASE_SEQUENCE=3
export SOURCE_DATE_EPOCH=$(git show -s --format=%ct HEAD)
make portable
make release-arm64
```

`make release-arm64` uses SSH alias `pi` and the existing `~/git/lca` clone.
It requires a clean `main` on the Pi, fetches `origin/main`, checks it matches
the local commit, and fast-forwards without resetting local work. The Pi
needs the native build prerequisites and Git access to the repository.
It verifies dependencies, builds and smoke-tests natively, then this machine
downloads and checks the binary against the Pi's SHA-256 and build metadata.
It won't replace an existing output directory, install, sign or publish.

Sign both artifacts here. Trust the Pi as a builder: the receipt checks for
transfer errors and mismatched artifacts, not a compromised build machine.
Never copy the private key to the Pi.

```sh
dir=build/standalone/$(git describe --tags --exact-match)
key="$HOME/.config/lca/signing/release.pem"
python3 scripts/sign-release.py build/standalone/portable/lca \
  "$key" "$dir/x86"
python3 scripts/sign-release.py "$dir/arm64/lca-linux-arm64" \
  "$key" "$dir/arm" --arm64-info "$dir/arm64/build-info.json"
lca update --check "$dir/x86"
```

Check the signed `arm` bundle with `lca update --check` on the Pi as well.
Push the release tag after verification.

Upload only the three files from `github/` per target to a draft GitHub
Release on `forkfork/lca`. Publish as latest only after checking every target.
The [latest asset links](https://docs.github.com/en/repositories/releasing-projects-on-github/linking-to-releases)
use `lca-TARGET`, `lca-TARGET.manifest.json` and `lca-TARGET.manifest.sig`.
`lca update --check` verifies the latest bundle without installing it;
`lca update` installs it. Neither runs automatically. A missing asset fails
closed. No GitHub credential is required.

For offline use, transfer the signed bundle directory. `lca update --check DIRECTORY`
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
