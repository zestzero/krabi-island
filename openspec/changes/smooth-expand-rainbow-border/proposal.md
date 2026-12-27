# Proposal

## Why

Expanding and collapsing the notch still feels abrupt: size, shadow, and content swap in a way that can hitch instead of reading as one continuous morph. The expanded island also uses a faint hairline stroke, so the open state does not look as distinctive as the rest of the overlay.

## What Changes

- Smooth expand and collapse so width, height, corner radius, shadow, and content fade interpolate together, without a visible jump when the island opens or closes.
- Keep hover delays, pin, Escape, outside-click, and Reduce Motion behavior.
- Show a shining rainbow border only while the island is expanded. Compact and peek keep the current look.
- Stop the shine animation when Reduce Motion is on, while still showing a visible rainbow stroke on the expanded island.
- Update expanded screenshots and README copy for the rainbow border.

## Capabilities

### New Capabilities

### Modified Capabilities

- `island-overlay`: Expand and collapse motion become a continuous morph, and the expanded island gains a shining rainbow border.

## Impact

- Swift sources under `src/`, especially island motion tokens, shape animation, and the expanded overlay stroke.
- Debug snapshots of the expanded island.
- README feature docs and live screenshots of the expanded state.
- No new third-party runtime dependencies.
