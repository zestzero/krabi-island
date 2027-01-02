# Design

## Context

Settings already shares an observable store with the island. All three island presentations stay mounted during the shape morph.

## Goals / Non-Goals

Use the current winner snapshot and shape, preserve accessory activation and card interactions, and keep the preference independent of source order and plugin enablement.

## Decisions

- Persist the enabled loading effects together in SettingsStore using the stable UserDefaults values `icon` and `expandedBorder`. Each toggle changes one effect.
- Derive the cue from visible mode, winner snapshot, enabled effects, and the live SwiftUI Reduce Motion environment. Pause animation schedules as soon as the effect becomes ineligible.
- Trim the existing shape's open outline and extend its ends to the screen edges. A click-through panel draws the sweep and tracks the island's position and morph. The steady highlight follows the island itself.

## Risks / Trade-offs

- Hidden island content stays mounted → Gate animation on display mode and hide inactive island content from accessibility.

## Migration Plan

Missing or unreadable preferences enable only Loading icon. A recognized single-effect value enables that effect.
