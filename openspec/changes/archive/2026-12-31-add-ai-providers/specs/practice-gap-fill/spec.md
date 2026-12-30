# Spec Delta

## MODIFIED Requirements

### Requirement: Preparation failure
When the tasks cannot be generated, the system SHALL show the reason and offer to try again. It SHALL NOT wait for a rate limit to pass by itself, and no progress SHALL change.

#### Scenario: Offline
- **WHEN** the device has no network
- **THEN** the screen says so and offers "Retry"

#### Scenario: No key
- **WHEN** AI is not set up
- **THEN** the screen asks to set up AI and offers to open settings
