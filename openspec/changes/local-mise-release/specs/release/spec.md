# Spec Delta

## Purpose

Publishes downloadable Apple Silicon Phi Phi Island builds from a maintainer Mac through mise tasks and GitHub Releases.

## ADDED Requirements

### Requirement: GitHub Actions do not publish
The repository SHALL NOT use GitHub Actions to test, build, or publish Phi Phi Island. A pull request update or a merge to `main` SHALL NOT start a Mac runner job and SHALL NOT create a GitHub Release.

#### Scenario: Pull request does not start CI
- **WHEN** a pull request is opened or updated
- **THEN** no GitHub Actions build job starts, and no GitHub Release is created

#### Scenario: Main merge does not publish
- **WHEN** `main` is updated
- **THEN** no GitHub Actions release job starts, and no GitHub Release is created

### Requirement: mise local tasks
The repository SHALL provide mise tasks that install the pinned `cmake` and `gh` tools and run the local build, test, package, and release flows. Direct script commands SHALL remain usable when the required tools are already on `PATH`.

#### Scenario: Maintainer builds with mise
- **WHEN** a maintainer runs `mise install` and `mise run build` on an Apple Silicon Mac with Xcode command-line tools
- **THEN** Phi Phi Island builds without requiring a separately installed CMake

#### Scenario: Direct scripts still work
- **WHEN** a contributor runs `./scripts/build.sh` or `./scripts/test.sh` and `cmake` is already on `PATH`
- **THEN** the build or tests run without invoking a mise task

### Requirement: Local release publish
A maintainer SHALL publish by running the local release task on `main`. The first publish SHALL keep version `0.1.0` and build `1`. A later publish SHALL bump the version, commit `chore: release X.Y.Z`, tag `vX.Y.Z`, and create the GitHub Release. A failed guard, test, build, version check, or packaging step SHALL publish nothing and SHALL leave `main` unchanged.

#### Scenario: First local publish
- **WHEN** a maintainer runs the local release task on `main` and no `vX.Y.Z` tag exists
- **THEN** GitHub Release `Phi Phi Island 0.1.0` is published from the current app version without a version bump

#### Scenario: Later local publish
- **WHEN** a maintainer runs the local release task on `main` after `v0.1.0` exists
- **THEN** the version is bumped, `main` receives `chore: release X.Y.Z`, and GitHub Release `Phi Phi Island X.Y.Z` is published

#### Scenario: Failed package publishes nothing
- **WHEN** the local release task fails during test, build, or packaging
- **THEN** no commit, tag, or GitHub Release is created, and `assets/Info.plist` keeps its previous version

### Requirement: Conventional Commit version bumps
After the first release, the next version SHALL bump from the latest `vX.Y.Z` tag using non-merge commits since that tag. `feat!:` or a `BREAKING CHANGE` footer SHALL bump major. `feat:` SHALL bump minor. Any other commit SHALL bump patch. Each bump SHALL increment the build number by 1.

#### Scenario: Feature commit bumps minor
- **WHEN** a later local publish includes a `feat:` commit since the latest tag
- **THEN** the published version increases the minor number and resets patch to 0

#### Scenario: Docs commit bumps patch
- **WHEN** a later local publish includes only non-feature, non-breaking commits since the latest tag
- **THEN** the published version increases the patch number

### Requirement: Release guards
The local release task SHALL refuse to publish unless the machine is Apple Silicon macOS, the current branch is `main`, the working tree is clean, `gh` is authenticated, and the target `vX.Y.Z` tag does not already exist.

#### Scenario: Dirty tree is refused
- **WHEN** a maintainer runs the local release task with uncommitted changes
- **THEN** the task exits without committing, tagging, or creating a GitHub Release

#### Scenario: Existing tag is refused
- **WHEN** a maintainer runs the local release task and `vX.Y.Z` already exists for the version about to be published
- **THEN** the task exits without creating another GitHub Release

### Requirement: Downloadable Apple Silicon artifacts
Each GitHub Release SHALL include `Phi-Phi-Island-<version>-macos-arm64.zip`, `Phi-Phi-Island-<version>-macos-arm64.dmg`, and `SHA256SUMS`. The packaged app SHALL be arm64, ad-hoc signed, and require macOS 14 or later.

#### Scenario: Release assets
- **WHEN** a release is published
- **THEN** the GitHub Release contains the zip, the DMG, and checksums for that version
