# Krabi Island

A notch overlay for macOS. Krabi Island sits flush on the hardware notch, shows the highest-priority active source, peeks the current track when Music is winning, expands into that source’s card, and keeps ChatGPT, Orca, and Cursor status in Settings.

![Compact Krabi Island sitting in a MacBook notch, with artwork on the left wing and a waveform on the right](docs/screenshots/hero-compact.png)

## Compact

While Music is the winning source and something is playing, the island grows two wings around the notch: artwork on the left, a live waveform on the right. The center stays clear so the camera housing remains the body of the island.

![Close-up of the compact island on the notch with album art and waveform wings](docs/screenshots/compact.png)

If a higher-ranked tool is busy or waiting, the compact wings switch to that tool’s icon and an activity pulse, even while music is playing.

![Compact island showing ChatGPT busy with an activity pulse on the right wing](docs/screenshots/compact-ai.png)

## Peek

When Music is winning and the track changes, the island drops a short peek under the menu bar with artwork, title, artist, and the waveform, then folds back to compact. A higher-ranked tool suppresses the track peek.

![Track peek hanging from the notch with artwork, title, artist, and waveform](docs/screenshots/peek.png)

## Expanded

Hover the island to expand it, or click to pin it open. The expanded island shows only the winning source. Music keeps the Now Playing card with artwork, title, artist, a scrubber, and previous / play-pause / next. Click the artwork to open the source app. When Orca wins, the card shows phase, running-session metadata, and usage percentages when those details are available.

![Expanded island with Now Playing controls](docs/screenshots/expanded.png)

![Expanded island with the Orca card showing a running session and usage](docs/screenshots/expanded-orca.png)

## Settings

Open Settings from the menu-bar icon. Rank Music, ChatGPT, Orca, and Cursor, turn plugins on or off, and read each tool’s live status. The default order is Music, ChatGPT, Orca, Cursor, so playback still wins until you reorder.

## Use

| Action | Result |
| --- | --- |
| Hover the island | Expands after a short delay |
| Click the compact or peek island | Pins it open |
| Esc, or click outside | Collapses |
| `⌃⌥Space` | Toggles expand |
| Menu bar icon | Show Island, Settings…, or Quit |

The app is a menu-bar accessory (`LSUIElement`), so it stays out of the Dock and the Cmd-Tab switcher.

## Build

```bash
./scripts/build.sh
./scripts/test.sh
open "build/Krabi Island.app"
```

Requires macOS 14 or later, Xcode command-line tools, and CMake. The first build compiles the vendored helper into `third_party/mediaremote-adapter/build/`.

Now Playing uses the BSD-3 [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter). Investigation notes live in [`docs/reverse-engineering.md`](docs/reverse-engineering.md). Contribution notes live in [`CONTRIBUTING.md`](CONTRIBUTING.md).
