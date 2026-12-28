## Learned User Preferences

- Prefers a design or implementation plan before coding, then wants the approved plan implemented as written.
- Wants AI tool status to stay privacy-safe: process presence and coarse activity only, with Orca session metadata and usage when those details are shown.
- Prefers built-in ChatGPT, Orca, and Cursor status plugins compiled into the app.
- Wants README feature docs to use live screenshots captured from the actual notch.
- Wants Conventional Commit messages that map to semver, plus unit tests and visual tests for validation.
- Wants AI plugin status, enablement, and source ranking in a Settings window rather than on the menu bar or expanded island.
- Wants Phi Phi Island to stay a menu-bar accessory with no Dock icon or Cmd-Tab entry, including while Settings is open.
- Wants planning to use this repo's OpenSpec skills only, with Superpowers removed from the project.
- Prefers mise tasks wrapping the existing scripts for local build, test, packaging, and GitHub Releases, with publishing done on a Mac instead of GitHub Actions.

## Learned Workspace Facts

- Phi Phi Island is a macOS 14+ Apple Silicon menu-bar accessory (`LSUIElement`) with bundle id `app.phiphi.island`. `mise run build` wraps `./scripts/build.sh` with `swiftc`. Settings stays on accessory policy so the app stays out of the Dock and Cmd-Tab.
- The git repository root is this workspace; origin is `https://github.com/zestzero/phi-phi-island.git` and the default branch is `main`. The local checkout folder remains `phi-phi-island`.
- Now Playing uses the vendored BSD-3 `mediaremote-adapter` under `third_party/`; `mise install` provides CMake, and the first build compiles that helper with CMake.
- The island presents compact, peek, and expanded states. The highest-ranked presentable source owns compact wings and the expanded card; default order is Music, ChatGPT, Orca, Cursor.
- ChatGPT, Orca, and Cursor status plugins are built-in modules under `src/plugins/`; enablement persists in UserDefaults keys `plugin.<id>.enabled`, and ranking persists in `island.sourcePriority`.
- OpenSpec main specs cover `island-overlay`, `now-playing`, `plugin-host`, `ai-tool-status`, and `settings`; completed changes are archived under `openspec/changes/archive/`. Planning uses the repo OpenSpec skills only; Superpowers specs and skills are not used in this repo.
- Reverse-engineering artifacts stay under gitignored `work/`; local Cursor hook state under `.cursor/hooks/state/` is also gitignored.
- The app exposes a `phiphi` debug URL scheme for demo media, plugin phases, snapshots, state dumps, Settings, and source priority.
- Current app version is `0.1.0` in `assets/Info.plist`. Recent commits use Conventional Commit subjects; earlier history used sentence-style subjects.
- Unit tests live under `tests/` and run with `mise run test`, which wraps `./scripts/test.sh`.
- Releases are published locally with `mise run release` from a clean `main` checkout on Apple Silicon. Later publishes bump from Conventional Commits, tag `vX.Y.Z`, and attach an arm64 zip, DMG, and checksums. Merges to `main` do not publish by themselves.
