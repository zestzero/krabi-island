# Proposal

## Why

AI status currently lives on the expanded island, and Now Playing always wins compact wings while music is playing. People who care more about a running tool than playback have no way to reorder those sources or keep plugin controls off the menu bar.

## What Changes

- Add a Settings window for source priority, plugin enablement, and live plugin status.
- Move plugin toggles and the AI Tools list out of the menu bar and expanded island into Settings.
- Rank Music, ChatGPT, Orca, and Cursor. Compact and expanded surfaces show only the highest-ranked presentable source.
- When Orca wins, the expanded island shows an Orca card with usage percentages and running-session metadata. Session titles, last replies, emails, and account IDs stay unused.
- Keep ChatGPT and Cursor featured cards to phase and app identity, because those tools have no safe session or usage source.
- Track peek runs only when Music currently owns the island.

## Capabilities

### New Capabilities

- `settings`: Settings window, persisted source order, and plugin controls moved off the menu bar.

### Modified Capabilities

- `island-overlay`: Compact, peek, expanded, and menu-bar behavior follow the ranked winner and no longer list AI tools on the expanded island.
- `now-playing`: Compact media wings, track peek, and the expanded Now Playing card appear only when Music is the winning source.
- `plugin-host`: Snapshots carry optional Orca session metadata and usage, and enablement is controlled from Settings.
- `ai-tool-status`: Orca may publish privacy-safe session metadata and usage percentages for the featured Orca card.

## Impact

- Swift sources under `src/`, including a Settings window and winner selection.
- `UserDefaults` key `island.sourcePriority` plus existing `plugin.<id>.enabled` keys.
- Debug `/state` output gains priority order and featured source.
- README feature docs and live screenshots.
- Orca CLI use expands to selected `agent list` metadata and slower `account list` usage windows. No new third-party runtime dependencies.
