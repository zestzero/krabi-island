# Tasks

## 1. Priority store and winner selection

- [x] 1.1 Add persisted source order with default Music, ChatGPT, Orca, Cursor, and verify a unit test covers defaulting and sanitizing unknown IDs
- [x] 1.2 Select the highest-ranked presentable source and verify unit tests cover Music winning, Orca beating Music, and idle or disabled tools being skipped
- [x] 1.3 Update debug `/state` to print priority order and featured source, and verify the dump includes those fields

## 2. Settings window

- [x] 2.1 Add a Settings window with reorderable source priority, plugin toggles, and live status, and verify `./scripts/build.sh` succeeds
- [x] 2.2 Replace menu-bar plugin toggles with Settings… and verify the menu no longer lists ChatGPT, Orca, or Cursor as check items

## 3. Winner-only island

- [x] 3.1 Drive compact wings, track peek, and expanded cards from the winning source and verify default order still shows media wings while music is playing
- [x] 3.2 Remove the expanded AI Tools list and verify expanded Orca-over-Music shows the Orca card instead of Now Playing

## 4. Orca details

- [x] 4.1 Parse allowlisted Orca session metadata and usage percentages and verify unit tests drop titles, last replies, emails, and account IDs
- [x] 4.2 Poll usage on a slower cadence and render the expanded Orca card with running sessions and usage when available, then verify the card omits missing fields

## 5. Docs and integration

- [x] 5.1 Update README for Settings, priority, and winner-only expanded behavior, and verify the documented menu and island actions match the app
- [x] 5.2 Rebuild, run unit tests, and verify default media priority, Orca-over-Music, Settings persistence, and privacy-safe Orca details

## Workflow follow-up

- Archive the change after review, once implementation is complete.
