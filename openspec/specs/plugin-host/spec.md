# plugin-host Specification

## Purpose

Registers built-in island plugins, polls them on a background cadence, and publishes a shared status snapshot the overlay and menu can read.

## Requirements

### Requirement: Built-in plugin registration
The app SHALL load a fixed set of compiled-in plugins at launch. Each plugin MUST have a stable identifier and a display name.

#### Scenario: Launch registers plugins
- **WHEN** the app finishes launching
- **THEN** the ChatGPT, Orca, and Cursor plugins are registered and available to the island

### Requirement: Shared status snapshot
The plugin host SHALL publish a snapshot for every registered plugin. Each snapshot MUST include the plugin identifier, display name, enablement, and one of: unavailable, idle, busy, waiting, or unknown. The Orca snapshot MAY also include privacy-safe running-session metadata and usage percentages when those details are available.

#### Scenario: Snapshot lists every plugin
- **WHEN** a client reads the current plugin snapshot
- **THEN** it includes one entry for each registered plugin with identifier, display name, enablement, and status

#### Scenario: Orca snapshot includes safe details
- **WHEN** Orca is running and the CLI returns session metadata or usage
- **THEN** the Orca snapshot includes running-session metadata and usage percentages without conversation text or account identity

### Requirement: Background polling
The plugin host SHALL refresh plugin status about every 1.5 seconds on a background queue and SHALL publish updates on the main actor. A failure in one plugin MUST NOT stop polling of the others.

#### Scenario: One plugin fails
- **WHEN** a plugin refresh throws or times out
- **THEN** that plugin reports unavailable or unknown and the remaining plugins still refresh

### Requirement: Plugin enablement
Each plugin SHALL be enabled by default. The user MUST be able to disable and re-enable a plugin from Settings, and that choice SHALL persist across launches.

#### Scenario: Disabled plugin is ignored
- **WHEN** the user disables a plugin
- **THEN** that plugin is omitted from island winner selection and Settings shows it as off

#### Scenario: Enablement persists
- **WHEN** the user disables a plugin and relaunches the app
- **THEN** that plugin remains disabled
