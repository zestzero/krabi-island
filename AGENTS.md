## Learned User Preferences

- Prefers a design or implementation plan before coding, then wants the approved plan implemented as written.
- Wants AI tool status to stay privacy-safe: process presence and coarse activity only, with Orca session metadata and usage when those details are shown.
- Prefers built-in ChatGPT, Orca, and Cursor status plugins compiled into the app.
- Wants README feature docs to use live screenshots captured from the actual notch.
- Wants Conventional Commit messages that map to semver, plus unit tests and visual tests for validation.

## Learned Workspace Facts

- Krabi Island is a macOS 14+ menu-bar accessory (`LSUIElement`) with bundle id `app.krabi.island`, built by `./scripts/build.sh` with `swiftc`.
- The git repository root is this workspace, with origin `https://github.com/zestzero/krabi-island.git` on branch `main`.
- Now Playing uses the vendored BSD-3 `mediaremote-adapter` under `third_party/`; the first build compiles that helper with CMake.
- The island presents compact, peek, and expanded states; compact media wings stay first while media is playing, and AI wings appear when media is idle and a plugin is busy or waiting.
- ChatGPT, Orca, and Cursor status plugins are built-in modules under `src/plugins/`; enablement persists in UserDefaults keys `plugin.<id>.enabled`.
- OpenSpec is initialized with `island-overlay` and `now-playing` specs; the `add-plugin-ai-status` change is implemented and not yet archived.
- Reverse-engineering artifacts and local investigation output stay under gitignored `work/`.
- The app exposes a `krabi` debug URL scheme for demo media, plugin phases, snapshots, and state dumps.
- Current app version is `0.1.0` in `assets/Info.plist`; existing commits use sentence-style subjects.
