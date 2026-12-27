# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Schedule per exercise type and language`
- TO: `### Requirement: Settings per exercise type and language`
- FROM: `### Requirement: Practice outside the schedule`
- TO: `### Requirement: Extra practice`

## MODIFIED Requirements

### Requirement: Practice screen
The system SHALL provide a "Practice" item in the drawer that opens a screen listing the exercise types for the active language, each with today's progress, a start action and a settings action. These settings SHALL NOT be part of Settings.

#### Scenario: Open practice
- **WHEN** the user taps "Practice" in the drawer
- **THEN** "Cards" is shown with today's progress, such as "4 of 10"

### Requirement: Settings per exercise type and language
The system SHALL keep for each exercise type and studied language the words per portion and the control check of learned words, and SHALL persist them. Defaults SHALL be 10 words and control check off. Exercises SHALL NOT have practice days.

#### Scenario: Separate languages
- **WHEN** the user sets 20 words for French
- **THEN** English keeps its own portion size

### Requirement: Today's portion
On every day the system SHALL count the words answered in today's portion toward the chosen size, and the user SHALL be able to start it whenever words are due.

#### Scenario: Interrupted portion
- **WHEN** the user answers 4 of 10 words, leaves, and returns the same day
- **THEN** the progress shows 4 of 10 and the portion continues with 6 words
