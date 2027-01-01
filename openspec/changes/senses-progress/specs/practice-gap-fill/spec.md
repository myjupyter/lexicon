# Spec Delta

## REMOVED Requirements

### Requirement: Fill the gaps exercise
**Reason**: The exercise no longer has its own progress.
**Migration**: Replaced by "Fill the gaps offered".

## ADDED Requirements

### Requirement: Fill the gaps offered
The system SHALL offer "Fill the gaps" on the practice screen as an exercise with its own settings and portions, following the scheduling rules of every exercise and sharing the progress of senses with the others.

#### Scenario: Shared progress
- **WHEN** a sense was answered in Cards and is not due until tomorrow
- **THEN** it is not asked in Fill the gaps today

## MODIFIED Requirements

### Requirement: Sentences for the sense and level
A sentence SHALL use the word in the marked sense being asked. Apart from that word, it SHALL match the user's level of the studied language, or B1 when no level is set. Its context SHALL point to one answer.

#### Scenario: Beginner
- **WHEN** the level is A2 and the word is rare
- **THEN** the rest of the sentence uses A2 language

#### Scenario: Marked sense
- **WHEN** the user marked "run" as "manage"
- **THEN** the sentence uses "run" in that meaning
