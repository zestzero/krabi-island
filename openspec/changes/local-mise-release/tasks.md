# Tasks

## 1. mise tasks

- [ ] 1.1 Add `mise.toml` that pins `cmake` 3.31.6 and `gh`, and defines `build`, `test`, `package`, and `release` tasks that call the existing scripts; verify `mise install` provides `cmake` and `mise tasks` lists those four tasks
- [x] 1.2 Update README Build instructions to `mise install`, `mise run build`, and `mise run test`, and verify the documented commands match the mise tasks

## 2. Local release

- [x] 2.1 Add `scripts/release.sh` that enforces the Apple Silicon, `main`, clean-tree, `gh` auth, and free-tag guards, bumps when needed, tests, builds, packages, then commits, tags, and creates the GitHub Release; verify a dry guard failure exits before any git write
- [x] 2.2 Restore `assets/Info.plist` when a later release fails after a local version write, and verify `tests/ReleasePublishTests.sh` covers dirty tree, existing tag, and plist restore
- [x] 2.3 Run `tests/ReleasePublishTests.sh` from `./scripts/test.sh` and verify the full test script passes
- [x] 2.4 Document local publish in CONTRIBUTING, including `mise run release` and Conventional Commit bump rules, and verify the Release section no longer describes automatic `main` publishes

## 3. Remove GitHub Actions

- [x] 3.1 Delete `.github/workflows/ci.yml` and `.github/workflows/release.yml`, and verify those files are gone and README still points downloads at GitHub Releases

## 4. Integration

- [ ] 4.1 Run `mise run test`, `mise run build`, and `mise run package`, and verify the zip, DMG, and `SHA256SUMS` are written without creating a GitHub Release

## Workflow follow-up

- Apply this change instead of `ci-publish`.
- Archive `local-mise-release` after review, once implementation is complete.
- Publish `0.1.0` later with `mise run release` on `main`.
