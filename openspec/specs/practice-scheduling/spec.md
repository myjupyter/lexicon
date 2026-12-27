# practice-scheduling Specification

## Purpose

Decides which words the user practises and when, keeps how well each word is learned, and records every answer, independently of the exercise type.

## Requirements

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

### Requirement: Progress per word and exercise
The system SHALL keep progress from 0 to 5 points for each word and exercise type. A score of 1 SHALL add 1 point, 0.5 SHALL add half a point, and 0 SHALL remove 2 points, never going below 0 or above 5.

#### Scenario: Forgotten word
- **WHEN** a word with 4 points is scored 0
- **THEN** it has 2 points

### Requirement: Growing intervals
After a scored answer the system SHALL set the next practice day from the whole part of the points: 0 gives 1 day, 1 gives 2, 2 gives 4, 3 gives 9, 4 and 5 give 21 days.

#### Scenario: Half point
- **WHEN** a word moves from 2 to 2.5 points
- **THEN** it returns in 4 days

### Requirement: Learned words
A word SHALL be learned when it has 5 points and its last two scored answers were both 1. A learned word SHALL leave regular portions.

#### Scenario: Helped answers only
- **WHEN** a word reaches 5 points with scores of 0.5
- **THEN** it is not learned and keeps returning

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

### Requirement: Portion composition
A portion SHALL hold at most the chosen number of words: first due words being learned, most overdue first, then new words, oldest first, then due control checks. Checks SHALL take at most 30 percent of a portion, rounded down but at least one. Only words with a finished card SHALL be included.

#### Scenario: Backlog
- **WHEN** 100 words are due and the portion is 10
- **THEN** the portion holds the 10 most overdue and the rest wait

#### Scenario: Checks do not crowd out
- **WHEN** 10 or more words are being learned and due and 50 checks are due
- **THEN** the portion holds no checks

### Requirement: Today's portion
On every day the system SHALL count the words answered in today's portion toward the chosen size, and the user SHALL be able to start it whenever words are due.

#### Scenario: Interrupted portion
- **WHEN** the user answers 4 of 10 words, leaves, and returns the same day
- **THEN** the progress shows 4 of 10 and the portion continues with 6 words

### Requirement: Repeat within a session
A word scored 0 SHALL be shown once more at the end of the session. That answer SHALL NOT change its progress.

#### Scenario: Second look
- **WHEN** a word is scored 0 and then typed correctly at the end
- **THEN** its points stay as they were after the score of 0

### Requirement: Extra practice
The system SHALL let the user at any time take another portion of due and new words, scored as usual, or repeat words already practised. In a repeat, only a score of 0 SHALL change progress.

#### Scenario: Cramming
- **WHEN** the user types a word correctly five times in repeats
- **THEN** its points and next practice day are unchanged

### Requirement: Forgot a word
The word details SHALL offer "I forgot this word" in their menu for a practised word, and confirm that it was reset. After confirmation the word SHALL have 0 points, not be learned, and be due today, for every exercise type.

#### Scenario: Restart from zero
- **WHEN** the user marks a learned word as forgotten
- **THEN** it appears in the next portion as a word being learned

### Requirement: Answer history
The system SHALL record every answer and every "Forgot" with its time, result, score, points before and after, and whether it was in a portion, extra, repeat or second look. Deleting a word SHALL delete its progress and history.

#### Scenario: Deleted word
- **WHEN** the user deletes a practised word
- **THEN** it is in no portion and has no history
