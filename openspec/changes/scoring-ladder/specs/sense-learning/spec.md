# Spec Delta

## MODIFIED Requirements

### Requirement: Score rings
The system SHALL show a ring with the score on each marked sense, beside the word in its details, and on the word in the list. The ring SHALL fill by the score divided by the goal of the language, be red for 0 to 3, yellow for 4 to 7 and light green from 8, and SHALL be a dark green circle with a check mark when learned.

#### Scenario: Learned at a lower goal
- **WHEN** the goal is 6 and a sense is learned with 6
- **THEN** it shows the check mark

#### Scenario: At the goal, not learned
- **WHEN** a sense reaches 8 from helped answers with a goal of 8
- **THEN** its ring is full, shows 8, and the sense keeps returning in practice

#### Scenario: Unmarked sense
- **WHEN** a sense is not marked
- **THEN** it shows no ring
