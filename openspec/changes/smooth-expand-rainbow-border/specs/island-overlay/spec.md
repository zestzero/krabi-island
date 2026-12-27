# Spec Delta

## ADDED Requirements

### Requirement: Smooth expand and collapse
When the island expands or collapses, width, height, corner radius, shadow, and content opacity SHALL interpolate as one continuous morph. Expand SHALL grow with a light bounce. Collapse SHALL shrink without overshoot. Hover delays, pin, Escape, outside-click, and pointer-leave collapse timing SHALL stay unchanged. When Reduce Motion is enabled, the island SHALL use a short fade instead of the spring morph.

#### Scenario: Expand morphs continuously
- **WHEN** a compact or peek island expands
- **THEN** the island grows to the expanded size with a continuous morph of size, corner radius, shadow, and content

#### Scenario: Collapse morphs continuously
- **WHEN** an expanded island collapses
- **THEN** the island shrinks to compact with a continuous morph and no overshoot

#### Scenario: Reduce Motion uses a short fade
- **WHEN** Reduce Motion is enabled and the island expands or collapses
- **THEN** the island uses a short fade instead of the spring morph

### Requirement: Expanded rainbow border
While the island is expanded, it SHALL show a shining rainbow border that follows the island shape. The shine SHALL travel around that border. Compact and peek islands SHALL keep their current border. When Reduce Motion is enabled, the expanded island SHALL show a static rainbow border and SHALL NOT animate the shine.

#### Scenario: Expanded island shows a shining rainbow border
- **WHEN** the island is expanded and Reduce Motion is off
- **THEN** a rainbow border is visible around the island and the shine travels around that border

#### Scenario: Compact and peek keep the current border
- **WHEN** the island is compact or peeking
- **THEN** the island does not show the expanded rainbow border

#### Scenario: Reduce Motion keeps a static rainbow border
- **WHEN** the island is expanded and Reduce Motion is enabled
- **THEN** the rainbow border is visible and the shine does not animate
