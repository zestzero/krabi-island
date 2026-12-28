# Spec Delta

## Purpose

Publishes downloadable Apple Silicon Phi Phi Island builds from GitHub Releases whenever `main` changes.

## ADDED Requirements

### Requirement: Pull request and main checks
The repository SHALL keep a CI workflow that can run unit tests and a full app build. Automatic pull request and `main` runs SHALL stay paused until a hosted Mac runner is available. A manual run SHALL NOT publish a release.

#### Scenario: Pull request checks stay paused
- **WHEN** a pull request is opened or updated
- **THEN** the CI workflow does not start a Mac build job, and no GitHub Release is created

#### Scenario: Manual CI run
- **WHEN** a maintainer starts the CI workflow by hand and a Mac runner is available
- **THEN** unit tests and the app build run, and no GitHub Release is created

### Requirement: Automatic main publish
Every merge to `main` SHALL publish a GitHub Release unless the head commit is the release bump commit `chore: release X.Y.Z`. A failed test, build, version check, or packaging step SHALL publish nothing.

#### Scenario: First main publish
- **WHEN** `main` is updated and no `vX.Y.Z` tag exists
- **THEN** CI publishes GitHub Release `Phi Phi Island 0.1.0` from the current app version without bumping

#### Scenario: Later main publish
- **WHEN** `main` is updated after `v0.1.0` exists
- **THEN** CI bumps the version, tags `vX.Y.Z`, and publishes a GitHub Release for that version

#### Scenario: Release bump commit does not loop
- **WHEN** the head commit subject is `chore: release X.Y.Z`
- **THEN** CI does not start another release

### Requirement: Conventional Commit version bumps
After the first release, the next version SHALL bump from the latest `vX.Y.Z` tag using non-merge commits since that tag. `feat!:` or a `BREAKING CHANGE` footer SHALL bump major. `feat:` SHALL bump minor. Any other commit SHALL bump patch. Each bump SHALL increment the build number by 1.

#### Scenario: Feature commit bumps minor
- **WHEN** a later `main` update includes a `feat:` commit since the latest tag
- **THEN** the published version increases the minor number and resets patch to 0

#### Scenario: Docs commit bumps patch
- **WHEN** a later `main` update includes only non-feature, non-breaking commits since the latest tag
- **THEN** the published version increases the patch number

### Requirement: Downloadable Apple Silicon artifacts
Each GitHub Release SHALL include `Phi-Phi-Island-<version>-macos-arm64.zip`, `Phi-Phi-Island-<version>-macos-arm64.dmg`, and `SHA256SUMS`. The packaged app SHALL be arm64, ad-hoc signed, and require macOS 14 or later.

#### Scenario: Release assets
- **WHEN** a release is published
- **THEN** the GitHub Release contains the zip, the DMG, and checksums for that version
