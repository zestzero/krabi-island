# Krabi Island

A notch overlay for macOS. Krabi Island sits flush on the hardware notch, shows Now Playing in compact wings, peeks the current track, expands into playback controls, and reports ChatGPT, Orca, and Cursor status.

![Compact Krabi Island sitting in a MacBook notch, with artwork on the left wing and a waveform on the right](docs/screenshots/hero-compact.png)

## Compact

While something is playing, the island grows two wings around the notch: artwork on the left, a live waveform on the right. The center stays clear so the camera housing remains the body of the island. When media is idle and ChatGPT, Orca, or Cursor is busy or waiting, the wings show that tool instead.

![Close-up of the compact island on the notch with album art and waveform wings](docs/screenshots/compact.png)

When media is idle and a tracked tool is busy or waiting, the compact wings switch to that tool’s icon and an activity pulse.

![Compact island showing ChatGPT busy with an activity pulse on the right wing](docs/screenshots/compact-ai.png)

## Peek

When the track changes, the island drops a short peek under the menu bar with artwork, title, artist, and the waveform, then folds back to compact.

![Track peek hanging from the notch with artwork, title, artist, and waveform](docs/screenshots/peek.png)

## Expanded

Hover the island to expand it, or click to pin it open. The Now Playing card shows artwork, title, artist, a scrubber, and previous / play-pause / next. Click the artwork to open the source app. Under the card, AI Tools lists ChatGPT, Orca, and Cursor as Idle, Busy, Waiting, Unknown, or Off.

![Expanded island with Now Playing controls and ChatGPT, Orca, and Cursor status](docs/screenshots/expanded.png)

## Use

| Action | Result |
| --- | --- |
| Hover the island | Expands after a short delay |
| Click the compact or peek island | Pins it open |
| Esc, or click outside | Collapses |
| `⌃⌥Space` | Toggles expand |
| Menu bar icon | Show Island, ChatGPT / Orca / Cursor toggles, or Quit |

The app is a menu-bar accessory (`LSUIElement`), so it stays out of the Dock.

## Build

```bash
./scripts/build.sh
open "build/Krabi Island.app"
```

Requires macOS 14 or later, Xcode command-line tools, and CMake. The first build compiles the vendored helper into `third_party/mediaremote-adapter/build/`.

Now Playing uses the BSD-3 [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter). Investigation notes live in [`docs/reverse-engineering.md`](docs/reverse-engineering.md).
