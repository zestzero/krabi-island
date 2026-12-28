# Reverse engineering notes: Veylit 2.5.0

Independent reconstruction notes for Phi Phi Island. Primary evidence is the Veylit Swift source under `work/veylit`. Shipped-artifact evidence comes from REA against `work/Veylit.app` (extracted from `work/Veylit.dmg`). Hopper and Ghidra were not used: the interesting behavior is in Swift source plus bundle resources.

## Shipped identity

| Field | Value | Evidence |
| --- | --- | --- |
| Bundle id | `app.veylit.mac` | REA `inspect_plist` (`work/rea-evidence/plist.json`) |
| Executable | `Veylit` | same |
| Version | 2.5.0 / 250 | same |
| `LSUIElement` | true | same; menu-bar accessory, no Dock icon |
| Min macOS | 14.0 | same, and Mach-O build metadata `minimum_os: 14.0` |
| Architectures | universal x86_64 + arm64 | REA `inspect_macho` (`work/rea-evidence/macho.json`) |
| Executable SHA-256 | `7556fab1e1ccca76d3e3be54845656a4e10bea501034fbf402a2136d8e10a78f` | same |
| Bundle SHA-256 | `ec2d53cfaaf3d23ce78b807238e86471d00910b2bc9cf60c9d0d45684d54e2ce` | REA `inspect_desktop_application` (`work/rea-evidence/desktop.json`) |
| Runtime family | native (AppKit / SwiftUI) | desktop inspection candidate `native`; no Electron/managed markers |
| Helper files | `Contents/Resources/mediaremote-adapter.pl`, `MediaRemoteAdapter.framework`, `MediaRemoteAdapterTestClient` | bundle listing plus desktop basis files |

Mach-O inspection selected the arm64 slice. Exports surviving strip are `__mh_execute_header` and `_main`. Linked frameworks include AppKit, SwiftUI, Carbon, QuartzCore, and Observation. Dispatch metadata (`work/rea-evidence/dispatch.json`) retained Swift class names matching the source architecture:

- `_TtC6Veylit16IslandController`
- `_TtC6Veylit11IslandPanel`
- `_TtC6Veylit11IslandModel`
- `_TtC6Veylit11MediaEngine`
- `_TtC6Veylit10MediaModel`
- `_TtC6Veylit17WaveformLayerView`

File strings on the stripped binary (`work/rea-evidence/strings-min16.json`, `--min-length 16`) still recover source-path and helper clues: `Veylit/Island.swift`, `IslandHostingView`, `/mediaremote-adapter.pl`, `/MediaRemoteAdapter.framework`, `https://github.com/ungive/mediaremote-adapter`.

Default string extraction on the 8.8 MB universal binary failed with a 32768-string window limit. Raising `--min-length` to 16 succeeded.

REA adapter-script strings (`work/rea-evidence/adapter-strings.json`) confirm the helper usage: `stream`, `get`, `send`, `seek`; `--micros` remaps `duration` / `elapsedTime` / `timestamp`; `send 2` toggles play/pause; seek position is microseconds.

## Build shape

Veylit has no Xcode project. `work/veylit/scripts/build.sh` compiles `src/*.swift` with `swiftc -O -swift-version 5 -module-name Veylit -target {arm64,x86_64}-apple-macosx14.0`, strips, `lipo`s a universal binary, then bundles the CMake-built mediaremote-adapter helper (lines 29–36, 51–54).

App launch is `src/main.swift` (lines 1–9): create `NSApplication`, set `AppDelegate`, run. `AppDelegate.applicationDidFinishLaunching` sets `.accessory`, constructs `IslandController`, and starts `MediaEngine.shared` (`src/App.swift` lines 28–34).

## Island window

Source: `work/veylit/src/Island.swift`.

The window is a fixed transparent canvas. It never resizes. Comments at lines 5–7 and 8–11 state the design: one 760×380 canvas pinned to the top center; the island animates inside it; pointer tracking is event-driven; the island is flush with the top edge and centered on the hardware notch when one exists.

Creation (`Island.swift` lines 91–120):

- `IslandPanel` is a borderless, non-activating `NSPanel`.
- Level is `statusBar + 1`.
- Opaque false, clear background, no shadow, not movable, `hidesOnDeactivate` false.
- Starts with `ignoresMouseEvents = true`.
- `NSHostingView` `sizingOptions = []` so SwiftUI cannot resize the window.
- Canvas size is `CGSize(width: 760, height: 380)` (line 75).

Geometry (`Island.swift` lines 134–151):

- Prefer a notched screen: `safeAreaInsets.top > 0` plus `auxiliaryTopLeftArea` / `auxiliaryTopRightArea`.
- Notch width is `max(120, right.minX - left.maxX)`; bar height is the safe-area top; center X is the midpoint of the gap.
- Non-notch Macs use menu-bar thickness for `barHeight` and screen mid-X. `IslandGeometry.baseWidth` is the hardware notch width, or 180 when there is no notch (`Models.swift` lines 116–122).
- Panel frame: `x = centerX - canvas.width/2`, `y = screen.frame.maxY - canvas.height`.

Hit testing (`Island.swift` lines 55–66, 153–200):

- `IslandHostingView.hitTest` only forwards points inside `hitRect()`. The transparent canvas does not steal clicks.
- `localPillRect` uses `targetSize`, includes the strip above the island, and insets by −4.
- Global/local mouse monitors decide `inside`. While inside, the panel accepts mouse events and a 30 Hz poll notices the pointer leaving (lines 202–255).
- `isInside` extends to the top of the screen so a fling to the top still hits the island (lines 198–200).

## Compact, peek, expanded

Source: `work/veylit/src/Models.swift`, `work/veylit/src/IslandViews.swift`.

`IslandMode` is `compact | peek | expanded` (`Models.swift` line 110). `displayMode` (`Models.swift` lines 168–174):

- `expanded` if `mode == .expanded`
- otherwise `peek` if a peek is showing
- otherwise `compact`

Compact media (`Models.swift` lines 176–189, 191–202): while media is active and playing, compact kind is `.media` with wing width 36. Compact layout is left wing | notch body | right wing (`IslandViews.swift` lines 92–114). Media compact content: artwork in the left wing (lines 118–127), Core Animation waveform in the right wing (lines 157–161).

Target sizes (`Models.swift` lines 232–245):

- Compact: `baseWidth + wing*2 + flare*2` wide, `barHeight` tall.
- Peek: at least 372 (or 320 in compact-island preference) plus flares, height `barHeight + 60`.
- Expanded: 500 + flares (432 if compact preference), height from header + card.

Interaction (`Island.swift` lines 223–316; `IslandViews.swift` line 47):

- Hover after 100 ms (50 ms if already peeking) expands unpinned, when `hoverExpand` is on.
- Click on a non-expanded island pins it open.
- Esc collapses (`IslandPanel.cancelOperation` → `collapse`, lines 42, 112, 304–317).
- Click outside the pill collapses (lines 258–262).
- Pointer leave while expanded and unpinned schedules collapse after 320 ms (lines 237–244).
- After collapse, hover is suppressed for 0.5 s (line 314).
- Menu-bar **Show Island** and global shortcut `⌃⌥Space` toggle expand (`App.swift` lines 86–120, 207–239).

Motion (`Design.swift` lines 14–27): grow spring `response 0.36 / damping 0.8`; shrink `0.3 / 0.94`; Reduce Motion becomes a 0.18 s ease.

Island shape (`Design.swift` lines 55–87): flush top, concave flares (`flare` 7, `Models.swift` line 164), squircle bottom corners. Compact notch-style fill is solid black (`IslandViews.swift` lines 62–66).

## New song peek

When the adapter reports a new `bundleID|title|artist` key and playback is active, Veylit skips the peek on the first track, then calls `IslandModel.showPeek(.track)` (`Engines.swift` lines 185–188). `showPeek` refuses if the island is already expanded or hovered, animates `peek`, and clears it after 3.2 s (`Models.swift` lines 279–287). Peek UI is a 60 pt row under the menu bar: artwork, title, artist, waveform (`IslandViews.swift` lines 252–285). `displayMode` then becomes `.peek` and `targetSize` grows.

## Now Playing pipeline

macOS has no public API for other apps’ Now Playing. Veylit vendors `ungive/mediaremote-adapter` (BSD-3) and runs `/usr/bin/perl mediaremote-adapter.pl <framework> stream --micros` (`Engines.swift` lines 62–66). Helper paths come from `VEYLIT_ADAPTER_DIR` or `Bundle.main.resourceURL` (lines 39–47). The helper is restarted with exponential backoff if it dies (lines 70–81). Abandoned helpers whose parent is 1 are killed with `pkill -P 1` (lines 53–59).

Stream lines are JSON objects with `type == "data"` and a `payload` dictionary. Diff updates merge into the last payload; `NSNull` deletes a key (`Engines.swift` lines 92–108). Applied fields include `title`, `artist`, `album`, `playing`, `bundleIdentifier` / `parentApplicationBundleIdentifier`, `durationMicros`, `elapsedTimeMicros`, `timestampEpochMicros`, `playbackRate`, `artworkData` (base64), `prohibitsSkip` (lines 124–191).

Controls (`Engines.swift` lines 227–248):

- toggle play/pause: `send 2`
- next: `send 4`
- previous: `send 5`
- seek: `seek <microseconds>`, debounced 80 ms

Expanded Now Playing is `MediaCard` (`Cards.swift` lines 30–69): artwork, title/artist, scrubber, transport. Empty state: “Nothing playing”. Scrubber uses elapsed/duration and seeks through `MediaModel.scrub` (`Cards.swift` lines 130–154; `Models.swift` lines 333–342).

## Reconstruction rules for Phi Phi Island

Reimplement the recovered rules with Phi Phi Island branding. Do not vendor Veylit Swift files. Vendor only `mediaremote-adapter`. Keep clone, DMG, extracted app, and REA JSON under `work/`.

MVP scope: notch overlay, compact / peek / expanded, Now Playing wings and controls, menu-bar Show Island / Quit, `⌃⌥Space`. Out of scope: Drop, clipboard, notes, shelf, spaces, lock screen, privacy, Bluetooth, calendar, HUDs, updater, TelemetryDeck.

## Phi Phi Island verification on this Mac

Built with `./scripts/build.sh` to `build/Phi Phi Island.app`. This machine is a notched MacBook: `safeAreaInsets.top` measured as 38 pt, hardware notch body 220 pt.

Observed:

- Compact island sits flush on the notch. Screen capture of the compact state shows a 38 pt black band at the top center, with artwork in the left wing and a waveform in the right wing while YouTube/Dia was playing.
- Peek after a real track change (`next`) grew the island to 394×98 and showed the new title/artist.
- Expanded Now Playing showed artwork, title, scrubber, and transport. Toggle paused playback; seek to 30 s reported `elapsedTimeMicros: 30000000`; next/previous changed the live title.
- Debug expand/collapse matched the recovered sizes: compact 306×38, peek 394×98, expanded 514×240.

Hover, click-to-pin, and Esc were implemented from the recovered timings (100 ms hover expand, click pin, 320 ms leave collapse, Esc collapse). Computer Use lacked Accessibility/Screen Recording in this session, and synthetic mouse injection was blocked, so those pointer gestures were not re-driven after the last launch. The island hit-test still uses the recovered rule: the transparent 760×380 canvas ignores mouse events outside the island rect, and the compact screen capture still shows Dia’s menu titles and the system status items.
