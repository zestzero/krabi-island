# Design

## Context

See proposal.md for motivation. The app is a `swiftc` accessory with a flat `src/*.swift` compile, `IslandModel` compact kinds limited to idle and media, and Now Playing owned by `MediaEngine`. There is no plugin boundary today.

## Goals / Non-Goals

**Goals:**
- A small in-process plugin protocol compiled into the existing app.
- Privacy-safe busy/idle detection for ChatGPT, Orca, and Cursor.
- Compact and expanded island surfaces that leave current media behavior intact.

**Non-Goals:**
- Runtime drop-in bundles or helper processes.
- Session titles, quota, conversation text, or Accessibility scraping.
- Auto-launching the tracked apps.

## Decisions

### Built-in Swift modules
Compile ChatGPT, Orca, and Cursor adapters into the app behind `IslandPlugin`. This matches the current `swiftc` build and signing model. Runtime bundles and out-of-process helpers were rejected for v1 because they add packaging and isolation cost before the status contract is proven.

### Status model
Use `unavailable | idle | busy | waiting | unknown`. Compact activity is the OR of enabled plugins in `busy` or `waiting`. `unknown` does not light compact wings, so a running ChatGPT with no safe signal does not fake activity.

### Detection sources
- Shared: `NSWorkspace.runningApplications` by bundle identifier.
- Orca: `orca status --json` and `orca agent list --json` only. Resolve `orca` from PATH and the app bundle CLI. Never call `orca open` or `orca agent read`.
- Cursor: bundle IDs `com.todesktop.230313mzl4w4u92` and `co.anysphere.cursor.nightly`. Busy if an agent-worker process is present or transcript/control files under `~/.cursor` changed within 8 seconds. Do not open `state.vscdb`.
- ChatGPT: bundle IDs `com.openai.codex` and `com.openai.chat`. Busy if files under `~/.codex/sessions` changed within 8 seconds. Otherwise `unknown` while running.

The 8-second window is a design parameter, not a user-facing requirement. Polling stays near 1.5 seconds.

### Island layout
Extend `CompactKind` with `ai`. Media playing still wins. Expanded height grows to fit a three-row tool list under Now Playing, staying inside the 760×380 canvas. Menu-bar items persist enable flags in `UserDefaults` keys `plugin.<id>.enabled`.

### Build
Change `scripts/build.sh` to compile `src/**/*.swift` so `src/plugins/` is included. Keep a single `PhiPhiIsland` binary.

## Risks / Trade-offs

- [Busy detection is heuristic for Cursor and ChatGPT] → Prefer `unknown` over a false Busy, and never read conversation contents.
- [Orca CLI may be missing from PATH] → Fall back to the app-bundled CLI, then `unknown` if still unreachable.
- [Polling CLIs every 1.5s] → Keep timeouts short and run off the main thread.
- [Expanded island grows] → Cap the tool list at the three built-in plugins so the canvas still fits.

## Migration Plan

Ship as a normal app rebuild. No stored media state migrates. Plugin enable flags default to on. Rollback is reverting the app binary; leftover `UserDefaults` keys are ignored by older builds.
