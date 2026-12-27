# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Orca detail privacy
Orca featured details MUST omit session titles, last replies, account emails, and account identifiers. Missing usage or session fields SHALL be omitted rather than invented.

#### Scenario: Titles and replies stay hidden
- **WHEN** the agent list includes a session title or last reply
- **THEN** the island does not display that title or reply

#### Scenario: Missing usage is omitted
- **WHEN** Orca wins and usage percentages are unavailable
- **THEN** the Orca card still shows available session metadata and omits usage rows
