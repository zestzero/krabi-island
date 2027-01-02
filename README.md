<p align="center">
  <img src="docs/brand/logo.png" alt="Phi Phi Island logo" width="96" height="96">
</p>

# Phi Phi Island

Help shape a native island for the MacBook notch.

<p align="center">
  <img src="docs/brand/illustration.png" alt="Phi Phi Island illustration of limestone karsts ringing a turquoise lagoon, with boats on the Andaman Sea" width="480">
</p>

Phi Phi Island is named for [Phi Phi](https://en.wikipedia.org/wiki/Phi_Phi_Islands), the limestone islands in Krabi Province on Thailand’s Andaman coast. Steep karsts ring a turquoise lagoon, so boats are the way in. Phi Phi feels wild, social, and open. This island does too: a fun, natural home on the MacBook notch, ready for contributors, a party of tools, and new integrations.

A notch overlay for macOS. Phi Phi Island sits flush on the hardware notch, shows the highest-priority active source, peeks the current track when Music is winning, expands into that source’s card, and keeps ChatGPT, Orca, and Cursor status in Settings.

Want to help shape it? Start with [`CONTRIBUTING.md`](CONTRIBUTING.md).

![Compact Phi Phi Island sitting in a MacBook notch, with artwork on the left wing and a waveform on the right](docs/screenshots/hero-compact.png)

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

Open **Settings…** from the menu-bar icon. A sidebar groups options into **General**, **Agents**, **Appearance**, and **About**.

![Settings General pane with drag-to-reorder source priority](docs/screenshots/settings-general.png)

**General** — drag Music, ChatGPT, Orca, and Cursor to set island priority. Music shows Playing or Idle while something is active.

![Settings Agents pane with plugin toggles and live status](docs/screenshots/settings-agents.png)

**Agents** — turn ChatGPT, Orca, and Cursor on or off and read each tool’s live status.

**Appearance** has separate toggles for each loading effect. **Loading icon** is on by default and pulses the compact bars. **Expanded border** is off by default. When enabled, it sweeps from the screen's upper left, along the open island's left, bottom, and right edges, to the screen's upper right. With Reduce Motion enabled, these cues stay still.

![Expanded border highlight traveling around the island while ChatGPT is Busy](docs/screenshots/expanded-loading-border.png)

**About** — short app description, version, a link to the GitHub repository, and feedback via GitHub issues.

The default priority order is Music, ChatGPT, Orca, Cursor, so playback still wins until you reorder.

## Use

| Action | Result |
| --- | --- |
| Hover the island | Expands after a short delay |
| Click the compact or peek island | Pins it open |
| Esc, or click outside | Collapses |
| `⌃⌥Space` | Toggles expand |
| Menu bar icon | Show Island, Settings…, or Quit |

The app is a menu-bar accessory (`LSUIElement`), so it stays out of the Dock and the Cmd-Tab switcher.

## Install

Phi Phi Island requires an Apple Silicon Mac running macOS 14 or later.

### Homebrew

```bash
brew install --cask zestzero/tap/phi-phi-island
```

### Manual download

Download the latest zip or DMG from [GitHub Releases](https://github.com/zestzero/phi-phi-island/releases), then move `Phi Phi Island.app` to Applications.

### First launch

Open Phi Phi Island from Applications. The app is not notarized. If macOS blocks it and you trust the download, click **Done**, then go to **System Settings → Privacy & Security → Open Anyway** and confirm.

## Build

```bash
mise install
mise run build
mise run test
open "build/Phi Phi Island.app"
```

Requires macOS 14 or later, Xcode command-line tools, and [mise](https://mise.jdx.dev/). `mise install` provides CMake. The first build compiles the vendored helper into `third_party/mediaremote-adapter/build/`.

Now Playing uses the BSD-3 [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter). Investigation notes live in [`docs/reverse-engineering.md`](docs/reverse-engineering.md). Contribution notes live in [`CONTRIBUTING.md`](CONTRIBUTING.md).
