# island-overlay Specification

## Purpose
Defines the macOS notch overlay window, its compact, peek, and expanded presentations, and the pointer, keyboard, and menu-bar interactions that move between those states.

## Requirements

### Requirement: Accessory overlay window
The app SHALL run as a menu-bar accessory with no Dock icon and SHALL show a borderless island overlay pinned to the top center of the preferred screen.

#### Scenario: Launch as accessory
- **WHEN** the app finishes launching
- **THEN** it uses accessory activation policy and the island overlay is visible at the top center of the notched screen when one exists, otherwise the main screen

#### Scenario: Settings keeps accessory policy
- **WHEN** Settings is open
- **THEN** the app stays a menu-bar accessory with no Dock icon and does not appear in the Cmd-Tab switcher

#### Scenario: Notch geometry
- **WHEN** the chosen screen has a hardware notch
- **THEN** the island sits flush with the top edge and is centered on the notch gap

### Requirement: Compact, peek, and expanded modes
The island SHALL present compact, peek, or expanded. Expanded wins over peek, and peek wins over compact.

#### Scenario: Default compact
- **WHEN** the island is not expanded and no peek is showing
- **THEN** the island is compact

#### Scenario: Hover expands
- **WHEN** the pointer stays inside the island while it is compact or peeking and hover-expand is allowed
- **THEN** the island expands unpinned after about 100 ms, or about 50 ms if it is already peeking

#### Scenario: Click pins expanded
- **WHEN** the user clicks a compact or peek island
- **THEN** the island expands and stays pinned open

#### Scenario: Escape collapses
- **WHEN** the expanded island receives Escape
- **THEN** the island collapses to compact and unpins

#### Scenario: Outside click collapses
- **WHEN** the island is expanded and the user clicks outside the island
- **THEN** the island collapses

#### Scenario: Pointer leave collapses unpinned
- **WHEN** the island is expanded, unpinned, and the pointer leaves
- **THEN** the island collapses after about 320 ms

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
The compact island SHALL show the highest-ranked presentable source. Music is presentable while playing. An enabled plugin is presentable while busy or waiting. A winning AI tool SHALL show that tool on the left and an activity indicator on the right. The indicator SHALL pulse only while the winning tool is busy and Reduce Motion is off. While the tool is waiting, the indicator SHALL remain visible and still, with the accessibility label “Waiting”.

#### Scenario: AI wings while media idle
- **WHEN** media is not playing and an enabled plugin is busy or waiting
- **THEN** the compact island shows AI activity wings for the highest-ranked presentable plugin

#### Scenario: The winning tool waits and resumes
- **WHEN** the same AI tool remains the winner as it changes from busy to waiting and back to busy with Reduce Motion off
- **THEN** its compact wings stay visible, and the indicator stops pulsing while waiting and resumes pulsing when busy again

#### Scenario: Higher-ranked tool beats music
- **WHEN** media is playing and a higher-ranked enabled plugin is busy or waiting
- **THEN** the compact island shows that plugin's AI activity wings

#### Scenario: Media wins compact
- **WHEN** media is playing and Music ranks above every presentable plugin
- **THEN** the compact island shows media wings

#### Scenario: Compact idle when nothing active
- **WHEN** media is not playing and no enabled plugin is busy or waiting
- **THEN** the compact island shows no AI activity wings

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
