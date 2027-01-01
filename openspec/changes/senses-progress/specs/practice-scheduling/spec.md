# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Progress per word and exercise`
- TO: `### Requirement: Progress per sense`

## MODIFIED Requirements

### Requirement: Progress per sense
The system SHALL keep progress from 0 to 10 for each sense, shared by all exercise types. A score of 1 SHALL add 2, 0.5 SHALL add 1, and 0 SHALL remove 4, never going below 0 or above 10.

#### Scenario: Forgotten word
- **WHEN** a sense with 8 is scored 0
- **THEN** it has 4

#### Scenario: Another exercise
- **WHEN** a sense gets 2 in Cards
- **THEN** it has 2 in Fill the gaps too

### Requirement: Growing intervals
After a scored answer the system SHALL set the next practice day of the sense from the whole part of half its score: 0 gives 1 day, 1 gives 2, 2 gives 4, 3 gives 9, 4 and 5 give 21 days.

#### Scenario: Half point
- **WHEN** a sense moves from 4 to 5
- **THEN** it returns in 4 days

### Requirement: Learned words
A sense SHALL be learned when it has 10 and its last two scored answers were both 1. A learned sense SHALL leave regular portions.

#### Scenario: Helped answers only
- **WHEN** a sense reaches 10 with scores of 0.5
- **THEN** it is not learned and keeps returning

### Requirement: Control check of learned words
The system SHALL have one control check setting for all exercise types and languages, set from the practice screen and off by default. When it is on, a learned sense SHALL become due again after the chosen number of days since its last scored answer. A score of 1 SHALL keep it learned; any lower score SHALL make it not learned. When the check was on in at least one schedule before this change, it SHALL start on with the shortest of their intervals.

#### Scenario: One setting
- **WHEN** the user switches the check on
- **THEN** learned senses become due again in every exercise and language

#### Scenario: Earlier checks
- **WHEN** English checked after 60 days and French after 30 days
- **THEN** the check is on with 30 days

#### Scenario: Check switched off
- **WHEN** 90 learned senses are due for a check and the user switches the check off
- **THEN** none of them appears in a portion and their progress is unchanged

#### Scenario: Failed check
- **WHEN** a learned sense is scored 0 in a check
- **THEN** it has 6 and returns as a sense being learned

### Requirement: Portion composition
A portion SHALL hold at most the chosen number of words, each asked in one marked sense: first words with a due sense being learned, most overdue first, then words with a new marked sense, oldest first, then due control checks. Checks SHALL take at most 30 percent of a portion, rounded down but at least one. Only words with a finished card SHALL be included.

#### Scenario: Backlog
- **WHEN** 100 words are due and the portion is 10
- **THEN** the portion holds the 10 most overdue and the rest wait

#### Scenario: Checks do not crowd out
- **WHEN** 10 or more words are being learned and due and 50 checks are due
- **THEN** the portion holds no checks

#### Scenario: One sense a day
- **WHEN** one marked sense of "book" was answered today and another was never practised
- **THEN** "book" is not asked again today

#### Scenario: Unmarked sense
- **WHEN** a sense is not marked
- **THEN** it is never asked

### Requirement: Forgot a word
The word details SHALL offer "I forgot this word" in their menu for a practised word, and confirm that it was reset. After confirmation every marked sense SHALL have 0, not be learned, and be due today.

#### Scenario: Restart from zero
- **WHEN** the user marks a learned word as forgotten
- **THEN** it appears in the next portion as a word being learned

### Requirement: Answer history
The system SHALL record every answer and every "Forgot" with its sense, time, result, score, progress before and after, and whether it was in a portion, extra, repeat or second look. Deleting a word SHALL delete the progress and history of its senses.

#### Scenario: Deleted word
- **WHEN** the user deletes a practised word
- **THEN** it is in no portion and has no history
