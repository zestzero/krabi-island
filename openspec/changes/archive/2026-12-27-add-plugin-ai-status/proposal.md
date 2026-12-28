# Proposal

## Why

Phi Phi Island currently shows only Now Playing. People running ChatGPT, Orca, and Cursor have no glanceable way to see whether those tools are idle, generating, or waiting on them. The island needs a built-in plugin host so those tools can report busy/idle status without replacing media.

## What Changes

- Add a built-in plugin host that registers compiled-in Swift plugins, polls them, and publishes a shared status snapshot.
- Add ChatGPT, Orca, and Cursor status plugins that report unavailable, idle, busy, waiting, or unknown from process presence and coarse local activity.
- Show a compact AI activity indicator when media is idle and any enabled plugin is busy or waiting. Keep media wings while media is playing.
- List each tool on the expanded island with its status, and let the user enable or disable each plugin from the menu-bar menu.
- Keep plugin detection privacy-safe: no prompts, replies, tokens, Keychain items, or conversation stores.

## Capabilities

### New Capabilities

- `plugin-host`: Registers built-in plugins, polls them, and exposes a shared status snapshot to the island.
- `ai-tool-status`: ChatGPT, Orca, and Cursor busy/idle detection and presentation on the island.

### Modified Capabilities

- `island-overlay`: Compact and expanded layouts gain a plugin activity surface, and the menu-bar menu gains per-plugin enable toggles.

## Impact

- Swift sources under `src/` and new plugin modules under `src/plugins/`.
- `scripts/build.sh` must compile nested Swift files.
- Debug `/state` output gains plugin snapshots.
- Menu-bar menu and `UserDefaults` for plugin enable flags.
- No new third-party runtime dependencies. Orca status uses the local `orca` CLI when present.
