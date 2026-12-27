# Design

## Context

See proposal.md for motivation. The app is built by `./scripts/build.sh` and tested by `./scripts/test.sh`. Version, packaging, and release-note scripts already exist from the unshipped `ci-publish` work. There is no GitHub Release yet. Hosted Mac runners stay queued, so those workflows cannot publish.

## Goals / Non-Goals

**Goals:**
- Make mise the documented local entry point for build, test, package, and publish.
- Keep the existing scripts as the implementation.
- Publish only when a maintainer runs the local release task.

**Non-Goals:**
- Developer ID signing and notarization.
- Intel or universal binaries.
- Homebrew or other distribution channels.
- Restoring GitHub Actions when a Mac runner appears.
- Publishing `0.1.0` as part of landing this change.

## Decisions

### Wrap scripts with mise tasks
`mise.toml` pins `cmake` and `gh`, and defines `build`, `test`, `package`, and `release` tasks that call the existing scripts. Alternative considered: mise only pins tools. That would leave publishing as a pile of manual steps. Alternative considered: move the logic into mise and retire the scripts. That would break the current `./scripts/build.sh` flow.

### Add `scripts/release.sh`
Publish orchestration lives with the other scripts. `mise run release` calls it. Alternative considered: put the sequence only in `mise.toml`. Keeping it in a script makes the release guards testable without mise.

### Remove GitHub Actions
Delete `.github/workflows/ci.yml` and `.github/workflows/release.yml`. Alternative considered: leave the workflows paused. A later `main` merge would still queue a Mac job that cannot run.

### Test, build, and package before any git write
A later release writes the new version locally, then runs tests, build, and packaging. Commit, tag, and `gh release create` happen only after those succeed. If they fail, restore `assets/Info.plist`. Alternative considered: the old CI order that committed and tagged before tests. A failed test would then leave `main` bumped with no release.

### First release keeps 0.1.0
If no `v*` tag exists, publish the current plist version. Later publishes bump from Conventional Commits.

### Ad-hoc signed Apple Silicon zip and DMG
Match the current local build. Notarization stays out of scope.

## Risks / Trade-offs

- [Publish is manual] → Document `mise run release` in README and CONTRIBUTING. A merge to `main` no longer creates a download.
- [Local machine is the release environment] → Guard for Apple Silicon, clean `main`, `gh` auth, and a free tag.
- [Ad-hoc signing] → README tells users to right-click Open on first launch.
- [Unshipped `ci-publish` artifacts still describe GitHub Actions] → This change is the plan to implement. Do not apply `ci-publish`.

## Migration Plan

Land mise, `scripts/release.sh`, tests, docs, and workflow deletion together. Rollback is reverting those files. The first public release remains a later `mise run release` on `main`.

## Open Questions

None.
