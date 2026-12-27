# settings Specification

## Purpose

Lets the user rank island sources, enable or disable AI status plugins, and inspect live plugin status from a dedicated Settings window.

## Requirements

### Requirement: Settings window
The app SHALL provide a Settings window opened from the menu-bar item. The window SHALL list Music, ChatGPT, Orca, and Cursor in priority order and SHALL show each plugin's live status as Idle, Busy, Waiting, Unknown, or Off.

#### Scenario: Open Settings
- **WHEN** the user chooses Settings from the menu-bar item
- **THEN** the Settings window appears with the current source order and plugin statuses, and the app stays a menu-bar accessory with no Dock icon or Cmd-Tab entry

#### Scenario: Plugin status in Settings
- **WHEN** Settings is open and a plugin's status changes
- **THEN** the window updates that plugin's displayed status

### Requirement: Source priority order
The user SHALL be able to reorder Music, ChatGPT, Orca, and Cursor. The order SHALL persist across launches. The default order SHALL be Music, ChatGPT, Orca, Cursor.

#### Scenario: Reorder sources
- **WHEN** the user moves Orca above Music in Settings
- **THEN** Orca ranks ahead of Music until the user changes the order again

#### Scenario: Order persists
- **WHEN** the user reorders sources and relaunches the app
- **THEN** Settings shows the saved order

### Requirement: Plugin enablement in Settings
The user SHALL be able to disable and re-enable each AI plugin from Settings. Enablement SHALL persist across launches.

#### Scenario: Disable a plugin from Settings
- **WHEN** the user turns a plugin off in Settings
- **THEN** that plugin stops contributing to island status until it is turned on again
