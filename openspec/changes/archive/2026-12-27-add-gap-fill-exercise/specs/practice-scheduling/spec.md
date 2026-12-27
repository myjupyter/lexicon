# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Schedule per exercise type and language`
- TO: `### Requirement: Settings per exercise type and language`
- FROM: `### Requirement: Practice outside the schedule`
- TO: `### Requirement: Extra practice`

## MODIFIED Requirements

### Requirement: Practice screen
The system SHALL provide a "Practice" item in the drawer that opens a screen listing the exercise types for the active language, each with today's progress, a start action and a settings action, and a control check action. These settings SHALL NOT be part of Settings.

#### Scenario: Open practice
- **WHEN** the user taps "Practice" in the drawer
- **THEN** "Cards" is shown with today's progress, such as "4 of 10"

### Requirement: Settings per exercise type and language
The system SHALL keep for each exercise type and studied language the words per portion, and SHALL persist it. The default SHALL be 10 words. Exercises SHALL NOT have practice days.

#### Scenario: Separate languages
- **WHEN** the user sets 20 words for French
- **THEN** English keeps its own portion size

### Requirement: Control check of learned words
The system SHALL have one control check setting for all exercise types and languages, set from the practice screen and off by default. When it is on, a learned word SHALL become due again after the chosen number of days since its last scored answer. A score of 1 SHALL keep it learned; any lower score SHALL make it not learned. When the check was on in at least one schedule before this change, it SHALL start on with the shortest of their intervals.

#### Scenario: One setting
- **WHEN** the user switches the check on
- **THEN** learned words become due again in every exercise and language

#### Scenario: Earlier checks
- **WHEN** English checked after 60 days and French after 30 days
- **THEN** the check is on with 30 days

#### Scenario: Check switched off
- **WHEN** 90 learned words are due for a check and the user switches the check off
- **THEN** none of them appears in a portion and their progress is unchanged

#### Scenario: Failed check
- **WHEN** a learned word is scored 0 in a check
- **THEN** it has 3 points and returns as a word being learned

### Requirement: Today's portion
On every day the system SHALL count the words answered in today's portion toward the chosen size, and the user SHALL be able to start it whenever words are due.

#### Scenario: Interrupted portion
- **WHEN** the user answers 4 of 10 words, leaves, and returns the same day
- **THEN** the progress shows 4 of 10 and the portion continues with 6 words
