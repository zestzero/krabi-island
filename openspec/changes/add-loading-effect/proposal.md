# Proposal

## Why

Users want to control which loading effects the island shows while the featured AI tool is busy.

## What Changes

- Add independent, persistent Loading icon and Expanded border toggles to Settings → Appearance.
- Offer the existing compact pulse and a traveling expanded outline. Honor live Reduce Motion changes.

## Capabilities

### New Capabilities

### Modified Capabilities

- `settings` gains separately configurable loading effects.
- `island-overlay` applies the selected effect according to the winner, phase, and display mode.

## Impact

Settings and island SwiftUI views, presentation tests, and README.
