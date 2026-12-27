# Tasks

## 1. Smooth expand and collapse

- [ ] 1.1 Drive size, corner radius, shadow, and content opacity from one expand/collapse morph, and verify hover expand and collapse animate those properties together with no discrete shadow jump
- [ ] 1.2 Keep hover delays, pin, Escape, outside-click, pointer-leave timing, and Reduce Motion's short fade, and verify those interactions still match the island-overlay spec
- [ ] 1.3 Add a unit test for morph-related presentation helpers if any are extracted, and verify `./scripts/test.sh` passes

## 2. Expanded rainbow border

- [ ] 2.1 Add an expanded-only shining rainbow stroke that follows the island shape, and verify compact and peek keep the current border
- [ ] 2.2 Pause the shine under Reduce Motion while keeping a static rainbow stroke, and verify expanded Reduce Motion shows the rainbow without animation
- [ ] 2.3 Add a unit test that the rainbow is visible only while expanded, and verify `./scripts/test.sh` passes
- [ ] 2.4 Capture live expanded screenshots from the actual notch and update README copy, and verify the docs show the rainbow border on the expanded island

## 3. Integration

- [ ] 3.1 Rebuild with `./scripts/build.sh`, run unit tests, and verify expand, collapse, rainbow shine, and Reduce Motion behavior on the live island

## Workflow follow-up

- Archive the change after review, once implementation is complete.
