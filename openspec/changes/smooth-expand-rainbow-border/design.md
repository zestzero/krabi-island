# Design

## Context

See proposal.md for motivation. The island already morphs inside a fixed transparent canvas. `IslandView` animates frame size and mode, and `IslandShape` can interpolate flare and corner radius. Shadow radius, shadow offset, and the overlay stroke still jump on mode changes, so expand and collapse do not read as one motion. `Motion.pick` already swaps springs for a 0.18 s fade when Reduce Motion is on.

## Goals / Non-Goals

**Goals:**
- One morph transaction for size, corner radius, shadow, and content fade on expand and collapse.
- Keep the existing compact, peek, and expanded borders.

**Non-Goals:**
- Changing hover delays, pin, Escape, outside-click, or pointer-leave timing.
- Adding a rainbow, glow, or other decorative border or background.
- Frame-accurate FPS instrumentation in unit tests.

## Decisions

### Drive shadow and stroke from the same morph
Keep expand on `Motion.grow` and collapse on `Motion.shrink`. Replace the discrete compact vs expanded shadow and stroke values with values derived from the current display mode so they interpolate under the same animation already applied to size and mode. Keep compact, peek, and expanded content mounted and fade opacity with that morph. Alternative considered: a custom CADisplayLink interpolator. That would duplicate SwiftUI animation and fight the existing shape animation.

### Tests
Extract chrome values for compact, peek, and expanded and cover them with a `swiftc` unit test. Rebuild with `./scripts/build.sh`.

## Risks / Trade-offs

- [Pointer tracking uses the target size, not the in-flight size] → Leave hit testing as it is; hover delays already absorb the morph.

## Migration Plan

Ship as a motion update with the next app build. No persisted settings change. Rollback is reverting the island motion sources.

## Open Questions

None.
