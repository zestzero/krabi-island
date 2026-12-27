# Design

## Context

See proposal.md for motivation. The island already morphs inside a fixed transparent canvas. `IslandView` animates frame size and mode, and `IslandShape` can interpolate flare and corner radius. Shadow radius, shadow offset, and the overlay stroke still jump on mode changes, so expand and collapse do not read as one motion. The expanded island currently draws a 0.5 pt white stroke at 7% opacity. `Motion.pick` already swaps springs for a 0.18 s fade when Reduce Motion is on.

## Goals / Non-Goals

**Goals:**
- One morph transaction for size, corner radius, shadow, and content fade on expand and collapse.
- An expanded-only shining rainbow border that follows `IslandShape`.
- Keep the rainbow cheap enough that the morph stays smooth.

**Non-Goals:**
- Changing hover delays, pin, Escape, outside-click, or pointer-leave timing.
- Rainbow borders on compact or peek.
- A Settings toggle for the rainbow.
- Frame-accurate FPS instrumentation in unit tests.

## Decisions

### Drive shadow and stroke from the same morph
Keep expand on `Motion.grow` and collapse on `Motion.shrink`. Replace the discrete compact vs expanded shadow and stroke values with values derived from the current display mode so they interpolate under the same animation already applied to size and mode. Content keeps an opacity transition, timed with that morph. Alternative considered: a custom CADisplayLink interpolator. That would duplicate SwiftUI animation and fight the existing shape animation.

### Isolate the rainbow in its own overlay
Draw the rainbow as a stroked `IslandShape` overlay using an angular rainbow gradient, with a traveling shine. Keep that overlay in a dedicated view so the morph path does not rebuild a full-island Timeline every frame more than necessary. Fade the rainbow in with the expanded state and hide it for compact and peek. Alternative considered: rotating a SwiftUI gradient on the whole island. That is simpler, but it couples shine redraws to the morph and is more likely to hitch.

### Pause shine under Reduce Motion
When `Motion.reduceMotion` is true, keep a static rainbow stroke on the expanded island and do not rotate the shine. Expand and collapse already fall back to the existing short fade. Alternative considered: hide the rainbow entirely under Reduce Motion. The spec keeps a visible rainbow so the expanded state still looks distinct.

### Tests and docs
Extract a tiny expanded-border visibility helper if needed and cover expanded vs compact/peek with a `swiftc` unit test. Capture live expanded screenshots from the actual notch for README. Rebuild with `./scripts/build.sh`.

## Risks / Trade-offs

- [Rainbow shine redraws hitch the morph] → Isolate the overlay and keep the shine to a stroke, not a full-island effect.
- [Pointer tracking uses the target size, not the in-flight size] → Leave hit testing as it is; hover delays already absorb the morph.
- [Angular gradient can look thin on the flares] → Stroke the same `IslandShape` path the island already uses, with a slightly thicker expanded stroke.

## Migration Plan

Ship as a visual update with the next app build. No persisted settings change. Rollback is reverting the overlay and motion sources.

## Open Questions

None. Reduce Motion keeps a static rainbow, as recorded in the spec.
