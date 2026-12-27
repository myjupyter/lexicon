# language-level Specification

## Purpose

Keeps the user's own estimate of how well they speak each studied language, so that features can match their difficulty to it.

## Requirements

### Requirement: Level scale
The system SHALL offer the levels A1, A2, B1, B2, C1 and C2, and a plus level for every one of them except C2, meaning above that level but not yet at the next. All levels SHALL be chosen from one wheel, and the system SHALL show a short description of each, including each plus level.

#### Scenario: Plus level
- **WHEN** the user chooses A1+
- **THEN** it has its own description, different from that of A1

#### Scenario: Highest level
- **WHEN** the user moves to the end of the wheel
- **THEN** the last level is C2 and there is no "C2+"

### Requirement: Level per studied language
The user SHALL be able to set the level of each studied language separately, from the "My languages" screen. A change SHALL be saved at once.

#### Scenario: Separate languages
- **WHEN** the user sets B1+ for English and A1 for French
- **THEN** the list shows "B1+" for English and "A1" for French

#### Scenario: Restart
- **WHEN** the app is restarted after a level was set
- **THEN** the level is unchanged

### Requirement: Level is optional
A studied language SHALL have no level until the user sets one, and the user SHALL be able to clear it. The app SHALL work the same without a level.

#### Scenario: Not set
- **WHEN** no level was set for a language
- **THEN** the list offers "Set level" for it

#### Scenario: Clear
- **WHEN** the user chooses "Not set"
- **THEN** the language has no level

### Requirement: Level of a hidden language
Hiding a language SHALL keep its level.

#### Scenario: Add back
- **WHEN** a language with level A2 is hidden and added again
- **THEN** its level is A2
