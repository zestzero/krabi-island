## MODIFIED Requirements

### Requirement: Compact AI activity
The compact island SHALL show the highest-ranked presentable source. Music is presentable while playing. An enabled plugin is presentable while busy or waiting. A winning AI tool SHALL show that tool on the left and an activity indicator on the right. The indicator SHALL pulse only while compact, Loading icon is enabled, the winning tool is busy, and Reduce Motion is off. While the tool is waiting, the indicator SHALL remain visible and still, with the accessibility label “Waiting”.

#### Scenario: AI wings while media idle
- **WHEN** media is not playing and an enabled plugin is busy or waiting
- **THEN** the compact island shows AI activity wings for the highest-ranked presentable plugin

#### Scenario: The winning tool waits and resumes
- **WHEN** the same AI tool remains the winner as it changes from busy to waiting and back to busy with Loading icon enabled and Reduce Motion off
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

#### Scenario: Static compact cues
- **WHEN** an AI winner is Busy or Waiting with Loading icon off or Reduce Motion enabled
- **THEN** the compact indicator stays still with distinct Busy and Waiting appearances and accessible phase labels

## ADDED Requirements

### Requirement: Expanded AI loading outline
The expanded island SHALL show a decorative highlight only when Expanded border is enabled and an enabled AI winner is Busy. It SHALL travel from the screen's upper-left edge to the island, follow its left, bottom, and right edges, and continue to the screen's upper-right edge.

#### Scenario: One-way sweep across the screen
- **WHEN** an eligible expanded outline animates with Reduce Motion off
- **THEN** each sweep follows the morphing shape without crossing its top, and the screen-edge highlight leaves menu-bar and island interactions available

#### Scenario: Eligibility changes while open
- **WHEN** the display mode, preference, winner, or winner phase changes
- **THEN** the currently eligible effect updates immediately, and Music, empty, and track-peek states show their usual presentation

#### Scenario: Both effects are enabled
- **WHEN** both effects are enabled and the featured AI tool is Busy with Reduce Motion off
- **THEN** compact mode pulses the icon and expanded mode runs the sweep

#### Scenario: Reduce Motion changes
- **WHEN** macOS Reduce Motion changes while the expanded highlight is eligible
- **THEN** the highlight stays steady with Reduce Motion on and travels along the outline with it off, and the card supplies the accessible phase text
