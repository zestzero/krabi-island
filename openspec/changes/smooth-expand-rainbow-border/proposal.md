# Proposal

## Why

Expanding and collapsing the notch still feels abrupt: size, shadow, and content swap in a way that can hitch instead of reading as one continuous morph.

## What Changes

- Smooth expand and collapse so width, height, corner radius, shadow, and content fade interpolate together, without a visible jump when the island opens or closes.
- Keep hover delays, pin, Escape, outside-click, Reduce Motion behavior, and the current island border.

## Capabilities

### New Capabilities

### Modified Capabilities

- `island-overlay`: Expand and collapse motion become a continuous morph.

## Impact

- Swift sources under `src/`, especially island motion and shape animation.
- No new third-party runtime dependencies.
