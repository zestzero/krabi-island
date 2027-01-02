## ADDED Requirements

### Requirement: AI loading effect preferences
Settings → Appearance SHALL provide separate keyboard-accessible toggles for Loading icon and Expanded border. Help text SHALL identify the featured Busy AI tool as the target.

#### Scenario: Default and fallback
- **WHEN** the saved loading effect is missing or unrecognized
- **THEN** Loading icon is on and Expanded border is off

#### Scenario: Change either loading effect
- **WHEN** the user toggles either effect
- **THEN** the island updates immediately without changing the other toggle, and Settings shows both saved states after reopening or relaunching
