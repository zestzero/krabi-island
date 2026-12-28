# Spec Delta

## MODIFIED Requirements

### Requirement: Settings window
The app SHALL provide a Settings window opened from the menu-bar item. The window SHALL include a sidebar with General, Agents, Appearance, and About. The General section SHALL list Music, ChatGPT, Orca, and Cursor in priority order. The Agents section SHALL show each AI plugin's live status as Idle, Busy, Waiting, Unknown, or Off.

#### Scenario: Open Settings
- **WHEN** the user chooses Settings from the menu-bar item
- **THEN** the Settings window appears with the sidebar and General selected, showing the current source order, and the app stays a menu-bar accessory with no Dock icon or Cmd-Tab entry

#### Scenario: Plugin status in Settings
- **WHEN** Settings is open on Agents and a plugin's status changes
- **THEN** the Agents section updates that plugin's displayed status

### Requirement: Source priority order
The user SHALL be able to reorder Music, ChatGPT, Orca, and Cursor in the General section by dragging rows. The order SHALL persist across launches. The default order SHALL be Music, ChatGPT, Orca, Cursor.

#### Scenario: Reorder sources by dragging
- **WHEN** the user drags Orca above Music in the General section
- **THEN** Orca ranks ahead of Music until the user changes the order again

#### Scenario: Reorder sources
- **WHEN** the user moves Orca above Music in Settings
- **THEN** Orca ranks ahead of Music until the user changes the order again

#### Scenario: Order persists
- **WHEN** the user reorders sources and relaunches the app
- **THEN** Settings shows the saved order in the General section

### Requirement: Plugin enablement in Settings
The user SHALL be able to disable and re-enable each AI plugin from the Agents section in Settings. Enablement SHALL persist across launches.

#### Scenario: Disable a plugin from Settings
- **WHEN** the user turns a plugin off in the Agents section
- **THEN** that plugin stops contributing to island status until it is turned on again

## ADDED Requirements

### Requirement: Settings About section
The About section SHALL show a short description of the app, a link to the project's GitHub repository, and a feedback action that opens the repository's GitHub issues page in the user's browser.

#### Scenario: Open feedback from About
- **WHEN** the user chooses the feedback action in the About section
- **THEN** the app opens the Phi Phi Island GitHub issues page in the default browser

### Requirement: Settings Appearance placeholder
The Appearance section SHALL be present in the sidebar and SHALL indicate that island theme and loading customization are not yet available.

#### Scenario: Open Appearance before customization ships
- **WHEN** the user selects Appearance in Settings
- **THEN** the detail area explains that appearance options are coming later and does not offer theme or loader controls