# Proposal

## Why

Settings is a single priority screen with chevron reordering and plugin controls mixed into the same list. People need categorized navigation (issue #7) and drag-and-drop priority, with room for future Agents and Appearance work without another layout rewrite.

## What Changes

- Add a left sidebar to Settings with **General**, **Agents**, **Appearance**, and **About**.
- **General**: island source priority only; reorder by drag-and-drop (remove chevron up/down).
- **Agents**: ChatGPT, Orca, and Cursor enablement and live status (moved off the priority list).
- **Appearance**: placeholder copy for future island theme and loading customization (no new prefs in v1).
- **About**: short app description, link to the GitHub repo, and a feedback action that opens GitHub issues.
- Widen the Settings window to fit sidebar + detail; keep menu-bar accessory policy (no Dock / Cmd-Tab) while Settings is open.

Ship in **phases** (see `tasks.md`): navigation shell and General first, then Agents, then About and Appearance placeholder, then README and visual validation.

## Capabilities

### New Capabilities

_None._

### Modified Capabilities

- `settings`: Sidebar navigation, section layout, drag reorder, Agents pane for plugins, About links, Appearance placeholder.

## Impact

- SwiftUI under `src/components/SettingsView.swift` (split into section views); optional `SettingsWindow` size tweaks in `src/SettingsWindow.swift`.
- Persistence unchanged: `island.sourcePriority`, `plugin.<id>.enabled`.
- README Settings section and live screenshots after UI stabilizes.
- Unit tests for accessory policy unchanged; manual or visual check for DnD and links.

## References

- GitHub issue: https://github.com/zestzero/phi-phi-island/issues/7