# Design

## Context

See proposal.md for motivation. Today `SettingsView` is one `VStack`: a “Priority” header, four rows with rank, name, status, plugin toggles, and chevron buttons wired to `SettingsStore.moveUp` / `moveDown`. `SettingsStore` already implements `move(from:to:)` for list reorder. Window is 420×460 via `SettingsController`. Accessory activation policy is centralized in `AppActivation` and covered by unit tests.

## Goals / Non-Goals

**Goals:**

- macOS-style Settings layout: sidebar selection + detail content.
- Phase 1 delivers shell + General with drag reorder only.
- Phase 2 moves AI plugin toggles and live status to Agents.
- Phase 3 delivers About (real links) and Appearance (honest placeholder).
- Preserve all existing persistence and island winner behavior.

**Non-Goals:**

- AI provider integration beyond built-in plugins (future Agents work).
- Island theme, vector loader, or custom GIF upload (future Appearance work).
- Persisting last-selected sidebar tab across launches (default to General is fine).
- Changing menu-bar items, debug URL scheme, or `plugin-host` / `island-overlay` winner rules.

## Decisions

### Navigation shell

Use SwiftUI `NavigationSplitView` with a sidebar listing four `SettingsSection` cases (`general`, `agents`, `appearance`, `about`) and a detail view switched on selection. Hold selection in `@State`, default `.general`. Icons: SF Symbols consistent with System Settings tone (e.g. `gearshape`, `cpu`, `paintbrush`, `info.circle`).

### General pane

Show explanatory copy and a reorderable list of all four sources (Music + three AI ids). Bind reorder to `SettingsStore.move(from:to:)` via `List` + `.onMove`. Remove chevron controls from the UI; keep `moveUp` / `moveDown` in the store for tests or debug if still referenced elsewhere. Music row shows playback idle/playing label only—no plugin toggle.

### Agents pane

List ChatGPT, Orca, Cursor: display name, live status (`PluginStatusModel`), enable toggle (`PluginHost`). No priority controls here.

### Appearance pane

Static placeholder: one short paragraph that theme and loading customization will arrive later. No `UserDefaults` keys.

### About pane

Short product description, link button to `https://github.com/zestzero/phi-phi-island`, feedback button opening `https://github.com/zestzero/phi-phi-island/issues/new` (or the issues list) via `NSWorkspace.shared.open`. Optionally show app version from `Bundle.main` short version string.

### Window geometry

After Phase 1, increase default content size (e.g. ~640×480 minimum) so sidebar and detail are usable. Title remains “Phi Phi Island Settings”.

### Phased delivery

| Phase | User-visible outcome |
|-------|----------------------|
| 1 | Sidebar + General DnD; Agents/About/Appearance show stub “select other panes in later phases” or minimal placeholder text |
| 2 | Agents fully functional |
| 3 | About links + Appearance placeholder copy |
| 4 | README + notch/settings screenshots |

Phases 2–3 can merge in one release if convenient; tasks stay grouped so apply can stop after any phase.

## Risks / Trade-offs

- **[NavigationSplitView on macOS 14]** → Standard pattern; fall back to `HStack` sidebar + detail only if split view misbehaves in accessory app (unlikely).
- **[DnD discoverability]** → Use list reorder handles; keep rank numbers visible.
- **[Wide window vs small screens]** → Set `minWidth`/`minHeight`; allow resize.

## Migration Plan

No data migration. Users opening Settings after upgrade see General selected with the same saved order and plugin flags; only layout and reorder interaction change.