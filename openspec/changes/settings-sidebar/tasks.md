# Tasks

Implementation is phased. Complete each phase before starting the next unless you explicitly scope apply to a single phase.

## 1. Phase 1 — Navigation shell and General

- [x] 1.1 Introduce sidebar navigation (`NavigationSplitView` or equivalent) with General, Agents, Appearance, and About; default selection General
- [x] 1.2 Implement General detail: priority copy plus reorderable list of four sources via drag-and-drop using `SettingsStore.move(from:to:)`; remove chevron up/down from the UI
- [x] 1.3 Bump Settings window minimum size in `SettingsController` for sidebar layout; verify `mise run build` succeeds
- [x] 1.4 Run unit tests (`mise run test`); verify `AppActivationTests` still pass (accessory policy with Settings open)
- [x] 1.5 Generate `compile_commands.json` (build hook + `mise run index`) so SourceKit resolves settings sources without an Xcode project

## 2. Phase 2 — Agents

- [x] 2.1 Implement Agents detail: ChatGPT, Orca, and Cursor rows with live status and enable toggles; remove plugin toggles and AI status from General rows
- [x] 2.2 Verify disabling a plugin from Agents stops island contribution while Settings shows updated status when open on Agents

## 3. Phase 3 — About and Appearance

- [x] 3.1 Implement About detail: app blurb, repository link, and feedback action opening GitHub issues via the default browser
- [x] 3.2 Implement Appearance detail: placeholder copy only (no new preferences)
- [x] 3.3 Manually verify About links open the correct URLs on macOS

## 4. Phase 4 — Documentation and visual validation

- [ ] 4.1 Update README Settings section for sidebar sections, drag reorder, and Agents location for plugin controls
- [ ] 4.2 Refresh live Settings screenshots used in README per project conventions
- [ ] 4.3 Final `mise run build` and `mise run test`; smoke-test priority drag persistence across relaunch