# Tasks

## 1. Plugin host

- [x] 1.1 Add the plugin protocol, status snapshot types, and host that registers ChatGPT, Orca, and Cursor; verify the types compile with `./scripts/build.sh`
- [x] 1.2 Poll plugins about every 1.5s off the main thread, isolate per-plugin failures, and publish snapshots on the main actor; verify debug `/state` lists all three plugins
- [x] 1.3 Persist per-plugin enable flags in UserDefaults with default on; verify a disabled plugin stays disabled after relaunch

## 2. AI tool plugins

- [x] 2.1 Implement shared running-app and recent-mtime helpers without reading file contents; verify helpers ignore conversation databases
- [x] 2.2 Implement the Orca plugin using process presence plus `orca status --json` and `orca agent list --json`; verify a missing CLI reports unknown and a working agent reports busy
- [x] 2.3 Implement the Cursor plugin from bundle IDs, agent-worker process presence, and transcript/control mtimes; verify it never opens `state.vscdb`
- [x] 2.4 Implement the ChatGPT plugin for unified and Classic bundle IDs plus `~/.codex/sessions` mtimes; verify a running app with no session signal reports unknown

## 3. Island and build

- [x] 3.1 Update `scripts/build.sh` to compile nested Swift files; verify `./scripts/build.sh` includes `src/plugins/`
- [x] 3.2 Show compact AI wings only when media is idle and an enabled plugin is busy or waiting; verify playing media still uses media wings
- [x] 3.3 Add the expanded AI Tools list, row activation for running apps, and menu-bar plugin toggles; verify expanded state lists ChatGPT, Orca, and Cursor
- [x] 3.4 Include plugin snapshots in debug `/state` and README usage notes; verify `/state` prints plugin identifiers and statuses

## 4. Integration verification

- [x] 4.1 Build, launch, and confirm existing compact, peek, and expanded Now Playing still work with demo media
- [x] 4.2 Confirm tools that are not running show Off, compact AI activity does not override playing media, and `openspec validate add-plugin-ai-status --strict` passes

## Workflow follow-up

- Archive the change after implementation and verification are complete.
