# Spec Delta

## MODIFIED Requirements

### Requirement: Add and hide languages
The system SHALL provide a "My languages" screen, opened by "Manage languages" in the drawer, that lists the studied languages and lets the user add or hide them, keeping at least one. Hiding a language SHALL NOT delete its words or categories.

#### Scenario: Hide the active language
- **WHEN** French is active and the user hides it
- **THEN** English becomes active and French is not in the drawer

#### Scenario: Add back
- **WHEN** a hidden language is added again
- **THEN** its words and categories are as they were

#### Scenario: Last language
- **WHEN** only one language is studied
- **THEN** it cannot be hidden

#### Scenario: Add a language
- **WHEN** the user taps "Add language"
- **THEN** only languages not yet studied are offered

#### Scenario: Nothing to add
- **WHEN** every offered language is studied
- **THEN** "Add language" is not shown
