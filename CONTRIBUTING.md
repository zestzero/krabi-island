# Contributing to Phi Phi Island

Thanks for helping improve Phi Phi Island. This is a macOS 14+ menu-bar accessory built with `swiftc`. There is no Xcode project.

## Setup

You need macOS 14 or later, Xcode command-line tools, and [mise](https://mise.jdx.dev/).

```bash
mise install
mise run build
mise run test
open "build/Phi Phi Island.app"
```

`mise run build` writes `compile_commands.json` at the repo root so SourceKit-LSP can resolve cross-file symbols without an Xcode project. After adding Swift files under `src/`, run `mise run build` or `mise run index` to refresh it.

The first build compiles the vendored Now Playing helper in `third_party/mediaremote-adapter/`.

## Workflow

1. Branch from `main`. Prefer names like `fix/short-description` or `feat/short-description`.
2. Plan behavior changes with OpenSpec skills before coding. Keep `openspec/specs/` as the source of truth for shipped behavior.
3. Keep the change focused. Do not mix unrelated refactors into a feature or fix.
4. Validate with unit tests and a live check of the island.
5. Open a pull request against `main`.

## Commits

Use Conventional Commits that map to semver:

- `fix:` for a bug fix
- `feat:` for a new feature
- `docs:` for documentation only
- `test:` for tests only
- `chore:` for tooling or maintenance
- `refactor:` for behavior-preserving code changes

Example: `fix: morph island size, shadow, and content together`

## Tests

- Add or update unit tests under `tests/` for extracted logic.
- Run `mise run test` before opening a pull request.
- For island UI changes, check compact, peek, and expanded on a live notch when one is available.
- README feature images must be live screenshots captured from the actual notch.

## Privacy

Status plugins must not read prompts, replies, session titles, account emails, tokens, Keychain items, or conversation stores. Orca featured details may use session workspace, repo, agent kind, session state, and usage percentages.

## What not to commit

- Build output under `build/`
- Local investigation output under `work/`
- Cursor hook state under `.cursor/hooks/state/`
- Secrets, tokens, or personal account data
- Reverse-engineering dumps outside the documented notes in `docs/`

## Release

Publish from a clean `main` checkout on an Apple Silicon Mac:

```bash
mise install
mise run release
```

`mise run release` bumps the version from Conventional Commit subjects when needed, tags `vX.Y.Z`, and attaches a zip, a DMG, and checksums to the GitHub Release. Keep Conventional Commit subjects so the bump type is correct: `feat:` is minor, `feat!:` or `BREAKING CHANGE` is major, and every other commit is patch. Merges to `main` do not publish by themselves.

### Homebrew

Publishing a stable GitHub Release with `mise run release` runs the [**Update Homebrew cask**](.github/workflows/update-homebrew.yml) workflow. It downloads the release `SHA256SUMS`, bumps `version` and `sha256` in the [Phi Phi Island cask](https://github.com/zestzero/homebrew-tap/blob/main/Casks/phi-phi-island.rb), and pushes to `zestzero/homebrew-tap` `main`. Draft and prerelease publishes are skipped.

**Repository setup:** add secret `HOMEBREW_TAP_TOKEN` — a fine-grained PAT with `contents: write` on `zestzero/homebrew-tap`. Without it, the workflow cannot push the cask bump.

**Manual fallback** if the workflow fails (do not republish the GitHub release):

```bash
gh release download vX.Y.Z --pattern SHA256SUMS --dir /tmp/phiphi-release
tag=vX.Y.Z
version="${tag#v}"
sha256="$(./scripts/homebrew-zip-checksum.sh /tmp/phiphi-release/SHA256SUMS "$version")"
./scripts/update-homebrew-cask.sh /path/to/homebrew-tap/Casks/phi-phi-island.rb "$version" "$sha256"
```

Then verify in the tap checkout with `brew fetch --cask zestzero/tap/phi-phi-island`, `brew audit --cask zestzero/tap/phi-phi-island`, commit, and push.

## Pull requests

Describe the user-visible change, how you tested it, and any OpenSpec change still waiting to be archived. Keep the diff reviewable.

New pull requests start from the [pull request template](.github/pull_request_template.md). Fill in each section, and mark any that do not apply.
