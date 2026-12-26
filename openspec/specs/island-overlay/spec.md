# island-overlay Specification

## Purpose
Defines the macOS notch overlay window, its compact, peek, and expanded presentations, and the pointer, keyboard, and menu-bar interactions that move between those states.

## Requirements

### Requirement: Accessory overlay window
The app SHALL run as a menu-bar accessory with no Dock icon and SHALL show a borderless island overlay pinned to the top center of the preferred screen.

#### Scenario: Launch as accessory
- **WHEN** the app finishes launching
- **THEN** it uses accessory activation policy and the island overlay is visible at the top center of the notched screen when one exists, otherwise the main screen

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
The menu-bar item SHALL offer Show Island and Quit. The global shortcut Control-Option-Space SHALL toggle expand.

#### Scenario: Show Island
- **WHEN** the user chooses Show Island from the menu-bar item
- **THEN** the island expands and pins open

#### Scenario: Shortcut toggles expand
- **WHEN** the user presses Control-Option-Space
- **THEN** a compact or peek island expands pinned, and an expanded island collapses

#### Scenario: Quit
- **WHEN** the user chooses Quit from the menu-bar item
- **THEN** the app terminates
