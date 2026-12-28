# Tasks

## 1. Versioning

- [x] 1.1 Add `scripts/next-version.sh` and `scripts/set-version.sh`, and verify `tests/ReleaseVersionTests.sh` covers first release, patch, minor, major, and ignored merge or release commits
- [x] 1.2 Run the version tests from `./scripts/test.sh` and verify the full test script passes

## 2. Packaging

- [x] 2.1 Add `scripts/package.sh` and `scripts/release-notes.sh`, and verify a build writes the zip, DMG, and `SHA256SUMS`
- [x] 2.2 Unzip the packaged app and verify `codesign -v --deep` succeeds

## 3. Workflows and docs

- [x] 3.1 Add `.github/workflows/ci.yml` for manual test/build checks, keep automatic pull request and `main` runs paused, and verify the workflow file is present
- [x] 3.2 Add `.github/workflows/release.yml` for automatic `main` publishes, and verify the workflow skips `chore: release X.Y.Z`
- [x] 3.3 Document download and automatic release behavior in README and CONTRIBUTING, and verify those sections point at GitHub Releases

## Workflow follow-up

- Merge the change to `main` so the first publish can create GitHub Release `Phi Phi Island 0.1.0`.
- Archive the change after the first successful publish.
