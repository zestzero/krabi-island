# Krabi Island

A notch overlay for macOS with compact, peek, and expanded states, plus Now Playing controls.

## Build

```bash
./scripts/build.sh
open "build/Krabi Island.app"
```

The app is a menu-bar accessory (`LSUIElement`). Hover the island to expand it, click to pin, Esc to collapse. `⌃⌥Space` toggles expand. Use the menu-bar item for Show Island / Quit.

Now Playing uses the vendored BSD-3 [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter).

Investigation notes: [`docs/reverse-engineering.md`](docs/reverse-engineering.md).
