# Proposal

## Why

Users cannot download a Phi Phi Island build today. Releases should come from GitHub automatically after `main` changes, without a local packaging step.

## What Changes

- Add a CI workflow that can run unit tests and a full app build, paused until a hosted Mac runner is available.
- Publish a GitHub Release on every merge to `main`, with automatic Conventional Commit version bumps.
- Attach an Apple Silicon zip, DMG, and checksums to each release.
- Document the download and automatic release flow.

## Capabilities

### New Capabilities

- `release`: Versioning, packaging, and GitHub Release publishing for downloadable macOS builds.

### Modified Capabilities

## Impact

- New scripts under `scripts/` and tests under `tests/`.
- New GitHub Actions workflows.
- README and CONTRIBUTING release docs.
- `assets/Info.plist` version fields change on later `main` merges.
