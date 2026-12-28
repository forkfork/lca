# Standalone release builds

`make standalone-fetch` verifies the archives in `scripts/dependencies.json`.
`make standalone` builds for the host, smoke tests and installs. For Linux
release artifacts, run `make portable-builder` (Docker, network required),
then `make portable` (network disabled). This builds separately under
`build/standalone/portable/lca`, checks for glibc requirements above 2.36
and runs the smoke tests in Debian 12. It does not replace the host install.
The base image is pinned; apt packages are not frozen. Linux ARM64 and native
macOS ARM64/x86_64 are experimental configurations, not validated releases.

## Offline releases

Build with `LCA_UPDATE_PUBLIC_KEY` pointing to an Ed25519 public PEM and
`LCA_RELEASE_SEQUENCE` set to a strictly increasing positive integer. Use a
checkout-relative public key path for Docker. Distribute the initial trusted
binary through an authenticated channel. Keep the private key outside the
checkout and builder. Ordinary unkeyed builds cannot self-update.

On the signing host, `python3 scripts/sign-release.py EXECUTABLE PRIVATE_KEY NEW_DIRECTORY`
runs the trusted native executable to read its metadata, then signs a manifest
with OpenSSL. Transfer the whole directory. `lca update --check DIRECTORY`
verifies the signature, target, newer sequence and executable digest without
installing. `lca update DIRECTORY` additionally runs a staged compatibility
check and atomically replaces the executable. Restart to use it. `lca rollback`
restores one previous local snapshot matching the current executable.

Use a trusted, user-owned install directory. The rollback snapshot is local
state, not a separately signed release. Sequence checks compare to the running
release, not a persistent high-water mark. There is no network feed, automatic
update, key rotation or production key included. `python3 tests/release.py`
uses temporary keys and disposable binaries; do not run concurrent builds in
the same output directory.
