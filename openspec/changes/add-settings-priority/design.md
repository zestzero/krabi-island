# Design

## Context

See proposal.md for motivation. Compact selection currently hard-codes media-first in `IslandModel.compactKind`. Expanded always stacks Now Playing and `AIToolsList`. Plugin toggles live in the menu bar. `OrcaPlugin` already calls `orca status --json` and `orca agent list --json`, but keeps only agent state. `orca account list --json` exposes `rateLimits` usage windows and can take several seconds.

## Goals / Non-Goals

**Goals:**
- Persist a four-source priority list and drive compact, peek, and expanded from the winner.
- A Settings window for order, enablement, and live status.
- Orca featured details limited to session metadata and usage percentages.

**Non-Goals:**
- Session titles, last replies, emails, or account IDs.
- ChatGPT or Cursor session browsers or usage meters.
- Runtime-loadable plugins.

## Decisions

### Ranked sources
Treat `music`, `chatgpt`, `orca`, and `cursor` as one ordered list in `UserDefaults` key `island.sourcePriority`. Default `[music, chatgpt, orca, cursor]` preserves current media-first behavior. Winner selection walks that list and picks the first presentable source. Recency no longer chooses among busy tools.

Music is presentable while `MediaModel.playing`. A plugin is presentable while enabled and `busy` or `waiting`. Idle, unknown, unavailable, and disabled sources are skipped.

### Settings window
Add an AppKit `NSWindow` hosting a SwiftUI settings view. Because the app is `LSUIElement`, opening Settings activates the app; closing it restores accessory policy when no other regular windows remain. The menu becomes Show Island, Settings…, Quit.

### Winner-only island
Compact wings follow the winner. Extra Orca detail is expanded-only. Track peek in `MediaEngine` runs only when Music is the current winner. Expanded layout drops `AIToolsList` and shows one card. Canvas height in `IslandController` grows if the Orca card exceeds the current 380 pt canvas.

### Orca details
Parse `agent list` JSON and copy only `state`, `mainAgentState`, `kind`, `agent`, `workspace`, `repo`, and `updatedAt`. Running sessions are those whose state or main state is busy or waiting. Show at most three.

Poll `account list --json` on a separate slower timer, about every 20 seconds, with a timeout long enough for the observed ~10s command. Copy only provider name plus window `usedPercent` and reset text. Prefer providers that match running session `agent` values when that mapping is known; otherwise show providers that have a usable percent.

ChatGPT and Cursor featured cards stay phase plus identity.

### Tests
Extract winner selection and Orca JSON filtering into pure helpers and cover them with a small `swiftc` test binary. Keep the app build as `./scripts/build.sh`.

## Risks / Trade-offs

- [account list is slow] → Keep it off the 1.5s plugin loop and reuse the last good usage snapshot.
- [CLI payloads contain titles, replies, and emails] → Decode into allowlisted structs and never copy the forbidden fields into snapshots.
- [LSUIElement Settings focus] → Temporarily switch activation policy while Settings is open.
- [Expanded Orca card is taller] → Recompute island size from visible session and usage rows, and enlarge the canvas if needed.

## Migration Plan

Ship as a normal rebuild. Missing `island.sourcePriority` uses the default order. Existing plugin enable flags keep working. Rollback is the previous binary; leftover priority defaults are ignored.
