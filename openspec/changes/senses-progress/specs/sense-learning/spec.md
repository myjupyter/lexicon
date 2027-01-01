# Spec Delta

## Purpose

Decides which senses of a word the user is learning and what that says about how well the word is known.

## ADDED Requirements

### Requirement: Marking senses to learn
Each sense in the word details SHALL have a button reading "Learn", or "Learning" when marked, that marks and unmarks it. At least one sense of a filled word SHALL stay marked. Unmarking SHALL keep the progress of the sense.

#### Scenario: Counter
- **WHEN** two of the four verb senses are marked and neither of the two noun senses
- **THEN** the verb tab shows "Learning 2 of 4 meanings" and the noun tab "Learning 0 of 2 meanings"

#### Scenario: Two parts of speech
- **WHEN** the user marks a noun sense and a verb sense of "book"
- **THEN** both are learned, each with its own progress

#### Scenario: Last mark
- **WHEN** only one sense is marked and the user tries to unmark it
- **THEN** it stays marked

#### Scenario: Marked again
- **WHEN** the user unmarks a practised sense and later marks it again
- **THEN** it has the progress it had before

### Requirement: Default mark
When the card of a word is first filled, the system SHALL mark the senses met in its saved texts, otherwise the first sense. A text saved later SHALL NOT change the marks.

#### Scenario: Word from a text
- **WHEN** "run" is saved from "She runs a small shop"
- **THEN** the sense about managing is marked

#### Scenario: Typed word
- **WHEN** the user types "run" without a text
- **THEN** its first sense is marked

#### Scenario: Later text
- **WHEN** a filled word is met in a new text in another sense
- **THEN** the marks stay as they were

### Requirement: Word score
The score of a word SHALL be the sum of the scores of its marked senses divided by their number, rounded down. A sense never practised SHALL count as 0. The word SHALL be learned when every marked sense is learned.

#### Scenario: One of two
- **WHEN** one marked sense has 10 and the other was never practised
- **THEN** the word has 5

#### Scenario: Fraction
- **WHEN** the marked senses have 9 and 2
- **THEN** the word has 5

#### Scenario: Unmarked sense
- **WHEN** the marked sense has 10 and an unmarked one has 2
- **THEN** the word has 10

### Requirement: Score rings
The system SHALL show a ring with the score on each marked sense, beside the word in its details, and on the word in the list. The ring SHALL be red for 0 to 3, yellow for 4 to 7, light green for 8 and 9, and for 10 a dark green circle with a check mark.

#### Scenario: Full score
- **WHEN** a sense has 10 from helped answers and is not yet learned
- **THEN** it shows the check mark and keeps returning in practice

#### Scenario: Unmarked sense
- **WHEN** a sense is not marked
- **THEN** it shows no ring

### Requirement: Marks survive a refill
A refill SHALL keep the mark and progress of a sense that the new content repeats. A marked or practised sense that the new content does not repeat SHALL stay in the card.

#### Scenario: Reworded sense
- **WHEN** a refill returns a marked sense with another meaning text and a shared translation
- **THEN** it stays marked with its progress

#### Scenario: Missing sense
- **WHEN** a refill returns nothing like a practised sense
- **THEN** the card still holds that sense with its progress
