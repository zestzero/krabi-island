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
