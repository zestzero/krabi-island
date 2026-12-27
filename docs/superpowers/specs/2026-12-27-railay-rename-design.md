# Railay Island rename

## Goal

Rename the shipping product from Krabi Island to Railay Island. Krabi is a province and town, not an island. Railay is the limestone peninsula in Krabi Province that already appears in the demo track title.

## Product identity

| Current | New |
| --- | --- |
| Krabi Island | Railay Island |
| KrabiIsland | RailayIsland |
| `app.krabi.island` | `app.railay.island` |
| `krabi://` | `railay://` |
| `KRABI_*` | `RAILAY_*` |
| `krabi.*` dispatch queues | `railay.*` |
| `build/Krabi Island.app` | `build/Railay Island.app` |

Keep the word Island. It remains the notch metaphor.

## In scope

- `assets/Info.plist`: display name, executable, bundle id, URL scheme name and value
- `scripts/build.sh`: app bundle path, module name, binary name
- App strings and accessibility labels in `src/App.swift`, `src/SettingsWindow.swift`, `src/IslandViews.swift`, `src/MediaEngine.swift`
- Internal labels: `krabi.media`, `krabi.plugins`, `krabi.orca.usage`
- `KRABI_ADAPTER_DIR` becomes `RAILAY_ADAPTER_DIR`
- Demo media: title `Railay`, artist `Railay`, album `Island`, track key `demo|Railay|Railay`
- Demo Orca repo label: `railay-island`
- Living docs: `README.md`, `CONTRIBUTING.md`, `AGENTS.md`, `docs/reverse-engineering.md`, `openspec/config.yaml`, `third_party/mediaremote-adapter/NOTICE.md`
- Source header comments in `src/main.swift` and `src/Design.swift`
- README branding: centered `docs/brand/logo.svg`, contributor pitch, Railay naming note, and a contribute line

## README branding

Header order:

1. Centered illustrated SVG logo of Railay limestone cliffs under a MacBook notch
2. Title `Railay Island`
3. Pitch: `Help shape a native island for the MacBook notch.`
4. Naming note: named for [Railay](https://en.wikipedia.org/wiki/Railay_Beach), the limestone peninsula in Krabi Province on Thailand’s Andaman coast. Cliffs cut it off from the mainland, so boats are the way in. Railay feels wild, social, and open. This island does too: a fun, natural home on the MacBook notch, ready for contributors, a party of tools, and new integrations.
5. Existing product sentence and hero screenshot
6. Contribute line pointing to `CONTRIBUTING.md`

## Out of scope

- GitHub repository `zestzero/krabi-island` and this workspace folder name
- Archived OpenSpec change files
- Historical plan `docs/superpowers/plans/2026-12-27-agents-semver-testing.md`
- README screenshots
- Compatibility aliases for the old bundle id or `krabi://` scheme
- macOS app icon and menu-bar glyph replacement

## Behavior notes

Changing the bundle id starts UserDefaults fresh, including plugin enablement and source ranking.

No compatibility aliases. The old `krabi://` scheme and `app.krabi.island` identity stop after this rename.

## Verification

1. `./scripts/build.sh` produces `build/Railay Island.app` with binary `RailayIsland`.
2. Built `Info.plist` contains `app.railay.island` and URL scheme `railay`.
3. `./scripts/test.sh` passes.
4. Search of shipping sources, scripts, plist, and living docs finds no remaining `Krabi`, `krabi`, or `KRABI`, except the out-of-scope files listed above and the unchanged GitHub URL in `AGENTS.md`.
