# Spec Delta

## MODIFIED Requirements

### Requirement: Menu bar and shortcut
The menu-bar item SHALL offer Show Island, Settings, and Quit. The global shortcut Control-Option-Space SHALL toggle expand.

#### Scenario: Show Island
- **WHEN** the user chooses Show Island from the menu-bar item
- **THEN** the island expands and pins open

#### Scenario: Shortcut toggles expand
- **WHEN** the user presses Control-Option-Space
- **THEN** a compact or peek island expands pinned, and an expanded island collapses

#### Scenario: Quit
- **WHEN** the user chooses Quit from the menu-bar item
- **THEN** the app terminates

#### Scenario: Toggle a plugin from the menu
- **WHEN** the user opens Settings from the menu-bar item and turns a plugin off
- **THEN** that plugin stops contributing to island status until it is turned on again

#### Scenario: Open Settings from the menu
- **WHEN** the user chooses Settings from the menu-bar item
- **THEN** the Settings window opens

### Requirement: Compact AI activity
The compact island SHALL show the highest-ranked presentable source. Music is presentable while playing. An enabled plugin is presentable while busy or waiting. A winning AI tool SHALL show that tool on the left and an activity indicator on the right.

#### Scenario: AI wings while media idle
- **WHEN** media is not playing and an enabled plugin is busy or waiting
- **THEN** the compact island shows AI activity wings for the highest-ranked presentable plugin

#### Scenario: Higher-ranked tool beats music
- **WHEN** media is playing and a higher-ranked enabled plugin is busy or waiting
- **THEN** the compact island shows that plugin's AI activity wings

#### Scenario: Media wins compact
- **WHEN** media is playing and Music ranks above every presentable plugin
- **THEN** the compact island shows media wings

#### Scenario: Compact idle when nothing active
- **WHEN** media is not playing and no enabled plugin is busy or waiting
- **THEN** the compact island shows no AI activity wings

## ADDED Requirements

### Requirement: Expanded winner card
The expanded island SHALL show only the winning presentable source. A Music winner SHALL show Now Playing. An Orca winner SHALL show an Orca card with usage and running-session metadata when those details are available. A ChatGPT or Cursor winner SHALL show that tool's phase and identity. If nothing is presentable, the expanded island SHALL show the empty Now Playing state. Activating a running tool card SHALL bring that app forward.

#### Scenario: Orca winner replaces Now Playing
- **WHEN** the island is expanded, Orca is busy or waiting, and Orca ranks above Music
- **THEN** the expanded island shows the Orca card and hides Now Playing

#### Scenario: Music winner keeps Now Playing
- **WHEN** the island is expanded, media is playing, and Music ranks above every presentable plugin
- **THEN** the expanded island shows the Now Playing card

#### Scenario: Empty expanded state
- **WHEN** the island is expanded and no source is presentable
- **THEN** the expanded island shows the empty Now Playing state

#### Scenario: Click winning tool
- **WHEN** the user activates a winning tool card whose app is running
- **THEN** that app is brought forward

## REMOVED Requirements

### Requirement: Expanded tool list
**Reason**: Plugin status and controls move to the Settings window, and the expanded island shows only the winning source.
**Migration**: Open Settings to inspect ChatGPT, Orca, and Cursor status or to enable and disable plugins.
