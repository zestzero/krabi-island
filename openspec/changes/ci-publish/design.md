# Design

## Context

See proposal.md for motivation. The app is built by `./scripts/build.sh` and tested by `./scripts/test.sh`. Version lives in `assets/Info.plist`. There is no GitHub Release yet.

## Goals / Non-Goals

**Goals:**
- Tag-free publishing from `main`, with CI creating the version tag.
- Keep local build and test scripts as the release pipeline.

**Non-Goals:**
- Developer ID signing and notarization.
- Intel or universal binaries.
- Homebrew or other distribution channels.
- Skipping docs-only or chore-only merges.

## Decisions

### Publish on every main merge
CI creates the bump commit, tag, and GitHub Release. Alternative considered: human-pushed tags. That was rejected so a downloadable build does not depend on a local release step.

### First release keeps 0.1.0
If no `v*` tag exists, publish the current plist version. Later merges bump from Conventional Commits. Alternative considered: bumping on the first publish. That would skip the already declared `0.1.0`.

### Ad-hoc signed Apple Silicon zip and DMG
Match the current local build. Alternative considered: notarization. That needs Apple credentials and is out of scope.

### Skip only the bot bump commit
The `chore: release X.Y.Z` commit is the loop guard. Every other `main` merge publishes, including docs.

### Pause automatic CI until a Mac runner is available
Keep `.github/workflows/ci.yml`, but trigger it only with `workflow_dispatch`. Alternative considered: keep automatic pull request checks. That left jobs queued on unavailable Mac runners and blocked the pull request.

## Risks / Trade-offs

- [Every main merge publishes] → Accept extra patch releases; keep Conventional Commit subjects accurate.
- [GITHUB_TOKEN cannot push to a protected main] → Document that branch protection would need a separate credential.
- [Ad-hoc signing] → README tells users to right-click Open on first launch.

## Migration Plan

Land the workflows on `main`. The first publish creates `v0.1.0`. Rollback is reverting the workflow and scripts.

## Open Questions

None.
