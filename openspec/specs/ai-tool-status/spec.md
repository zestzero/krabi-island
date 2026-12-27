# ai-tool-status Specification

## Purpose

Reports whether ChatGPT, Orca, and Cursor are running and whether they are idle, generating, or waiting on the user, using only process presence and coarse local activity.

## Requirements

### Requirement: Status vocabulary
Each AI tool plugin SHALL report unavailable when the tool is not running, idle when it is running with no generation in progress, busy when it is generating, waiting when it is blocked on the user and a reliable signal exists, and unknown when it is running but busy or idle cannot be determined safely.

#### Scenario: Tool not running
- **WHEN** the tool app is not running
- **THEN** the plugin reports unavailable

#### Scenario: Running with no generation signal treated as unknown only when needed
- **WHEN** the tool is running and no safe generation signal is available
- **THEN** the plugin reports unknown rather than inventing busy

### Requirement: Privacy-safe detection
Plugins MUST NOT read prompts, replies, session titles, account emails, tokens, Keychain items, or conversation stores, and MUST NOT decrypt conversation caches. Detection SHALL use process presence, a status CLI when one exists, and file modification times. Orca MAY also use session workspace, repo, agent kind, session state, and usage percentages from the Orca CLI.

#### Scenario: Conversation content is unused
- **WHEN** a plugin refreshes status
- **THEN** it does not read conversation text, session titles, account emails, credentials, or Keychain items

### Requirement: Orca status
The Orca plugin SHALL treat the Orca app as running from the workspace process list. When the Orca CLI is available it SHALL use status and agent-list output, mapping a working agent to busy and a user-blocked agent to waiting. It MUST NOT launch Orca just to poll, and MUST NOT read agent transcripts. When Orca is the winning source, the plugin MAY expose running-session metadata and usage percentages for the island.

#### Scenario: Working Orca agent
- **WHEN** Orca is running and an agent list reports a working agent
- **THEN** the Orca plugin reports busy

#### Scenario: Orca CLI missing
- **WHEN** Orca is running and the CLI cannot be reached
- **THEN** the Orca plugin reports unknown

#### Scenario: Featured Orca details
- **WHEN** Orca is the winning source and the CLI returns session metadata or usage
- **THEN** the island can show running count, workspace, repo, agent kind, state, and usage percentages

### Requirement: Cursor status
The Cursor plugin SHALL detect the Cursor app, including Nightly. It SHALL treat recent agent-transcript or worker-control file modification times, or a live agent-worker process, as busy. It MUST NOT open the Cursor state database.

#### Scenario: Recent Cursor agent activity
- **WHEN** Cursor is running and an agent transcript or worker control file was modified within the busy window
- **THEN** the Cursor plugin reports busy

#### Scenario: Cursor idle
- **WHEN** Cursor is running and no recent agent activity is observed
- **THEN** the Cursor plugin reports idle

### Requirement: ChatGPT status
The ChatGPT plugin SHALL treat the unified ChatGPT app and ChatGPT Classic as one tool. When Codex session files exist, recent modification times SHALL count as busy. If ChatGPT is running and no safe generation signal exists, the plugin SHALL report unknown.

#### Scenario: Recent Codex session activity
- **WHEN** ChatGPT is running and a Codex session file was modified within the busy window
- **THEN** the ChatGPT plugin reports busy

#### Scenario: ChatGPT running without a safe signal
- **WHEN** ChatGPT is running and no Codex session activity signal is available
- **THEN** the ChatGPT plugin reports unknown

### Requirement: Orca detail privacy
Orca featured details MUST omit session titles, last replies, account emails, and account identifiers. Missing usage or session fields SHALL be omitted rather than invented.

#### Scenario: Titles and replies stay hidden
- **WHEN** the agent list includes a session title or last reply
- **THEN** the island does not display that title or reply

#### Scenario: Missing usage is omitted
- **WHEN** Orca wins and usage percentages are unavailable
- **THEN** the Orca card still shows available session metadata and omits usage rows
