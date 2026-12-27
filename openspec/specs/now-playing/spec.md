# now-playing Specification

## Purpose
Shows the current system Now Playing session on the island, including compact wings, a track-change peek, and expanded playback controls.

## Requirements

### Requirement: Compact media wings
While media is active and playing and Music is the winning presentable source, the compact island SHALL grow wings around the notch: artwork or app icon on the left, and a waveform on the right.

#### Scenario: Playing media grows wings
- **WHEN** a Now Playing session is active and playing and Music is the winning source
- **THEN** the compact island shows artwork or the source app icon in the left wing and a waveform in the right wing

#### Scenario: Idle compact has no wings
- **WHEN** media is inactive or not playing
- **THEN** the compact island has no media wings

#### Scenario: Higher-ranked tool hides media wings
- **WHEN** media is playing and a higher-ranked enabled plugin is busy or waiting
- **THEN** the compact island does not show media wings

### Requirement: Track change peek
When the playing track identity changes after the first observed track, the island SHALL show a short peek with artwork, title, artist, and waveform, unless the island is already expanded or hovered, or unless Music is not the winning presentable source.

#### Scenario: New track peeks
- **WHEN** a new playing track is reported, it is not the first observed track, the island is compact and not hovered, and Music is the winning source
- **THEN** the island peeks the new title and artist, then returns to compact after a few seconds

#### Scenario: Peek skipped while expanded
- **WHEN** a new track is reported while the island is expanded or hovered
- **THEN** the island does not show a track peek

#### Scenario: Peek skipped when another source wins
- **WHEN** a new track is reported while a higher-ranked plugin is the winning source
- **THEN** the island does not show a track peek

### Requirement: Expanded Now Playing controls
When Music is the winning presentable source, or when no source is presentable, the expanded island SHALL show a Now Playing card with artwork, title, artist, scrubber when duration is known, and previous, play/pause, and next. Clicking artwork SHALL open the source app when its bundle identifier is known. When another source wins, the expanded island SHALL hide Now Playing.

#### Scenario: Expanded card while playing
- **WHEN** the island is expanded, media is active, and Music is the winning source
- **THEN** the Now Playing card shows artwork, title, artist, and transport controls

#### Scenario: Empty expanded state
- **WHEN** the island is expanded and no source is presentable
- **THEN** the card shows an empty Now Playing state

#### Scenario: Toggle playback
- **WHEN** the user activates play/pause on the expanded card
- **THEN** the current Now Playing session toggles play and pause

#### Scenario: Open source app
- **WHEN** the user clicks artwork on the expanded card and the source bundle identifier is known
- **THEN** the app opens that source application

#### Scenario: Tool winner hides Now Playing
- **WHEN** the island is expanded and a plugin is the winning source
- **THEN** the Now Playing card is not shown
