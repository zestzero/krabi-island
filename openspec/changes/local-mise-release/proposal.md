# Proposal

## Why

Users still cannot download a Phi Phi Island build. Hosted Mac runners are unavailable, so GitHub Actions cannot test, build, or publish this macOS app.

## What Changes

- Remove GitHub Actions workflows. Merges to `main` and pull requests no longer start CI or publish.
- Add `mise.toml` that pins `cmake` and `gh`, and wraps the existing build, test, package, and release scripts as mise tasks.
- Publish locally with `mise run release`: bump from Conventional Commits when needed, test, build, package, tag, and create the GitHub Release.
- Keep the existing scripts as the implementation. Direct `./scripts/...` commands still work when the required tools are on `PATH`.
- Update README and CONTRIBUTING with the mise setup, build, test, and local publish instructions.
- This change supersedes the unshipped `ci-publish` plan.

## Capabilities

### New Capabilities

- `release`: Local mise-driven versioning, packaging, and GitHub Release publishing for downloadable Apple Silicon builds.

### Modified Capabilities

## Impact

- New `mise.toml`, `scripts/release.sh`, and release-guard tests.
- Deletion of `.github/workflows/ci.yml` and `.github/workflows/release.yml`.
- README and CONTRIBUTING build and release docs.
- Later local publishes change `assets/Info.plist` and push a `chore: release X.Y.Z` commit plus tag `vX.Y.Z`.
