# Spec Delta

## ADDED Requirements

### Requirement: Ceiling of an exercise
A right answer SHALL raise a score no higher than the ceiling of what was asked: 3 for a choice from options, 6 for Cards, 8 for Fill the gaps. It SHALL NOT lower a score already above the ceiling.

#### Scenario: Ceiling reached
- **WHEN** a sense with 5 is typed right in Cards
- **THEN** it has 6

#### Scenario: Too easy
- **WHEN** a sense with 7 is chosen right from options
- **THEN** it keeps 7 and gets a new practice day

### Requirement: Learning goal
The system SHALL let the user choose from the practice screen, for each studied language, which exercises make up learning, at least one and by default all. The goal SHALL be the highest ceiling among them. An unchosen exercise SHALL NOT be offered.

#### Scenario: Cards only
- **WHEN** only Cards is chosen for French
- **THEN** a French sense can be learned at 6 and English is unaffected

#### Scenario: Raised goal
- **WHEN** the user adds Fill the gaps and confirms the number of senses shown as returning
- **THEN** learned senses below 8 are being learned again

#### Scenario: Lowered goal
- **WHEN** the user leaves only Cards and a sense has 6 and two full answers in a row
- **THEN** it is learned

### Requirement: Extra repetitions
The system SHALL let the user set, for each studied language, 0 to 3 extra repetitions, by default 0. A step SHALL then need that many typed right answers without help given while the score is at its ceiling, and the setting SHALL say that they are days apart. A change of the score or a failed answer SHALL restart the count. Changing the setting SHALL NOT make a learned sense unlearned.

#### Scenario: One more card
- **WHEN** 1 is set and a sense reaches 6 in Cards
- **THEN** it stays in Cards until one more word is typed right without help

#### Scenario: Last step
- **WHEN** 2 is set and a sense reaches the goal
- **THEN** it is learned after two more right answers without help

### Requirement: Senses an exercise takes
An exercise SHALL ask a sense being learned until the sense passes it, and the last chosen exercise until it is learned. A sense passes an exercise when its score is above the ceiling, or at it with the extra repetitions done. Control checks and repeats SHALL use any chosen exercise.

#### Scenario: New sense
- **WHEN** both exercises are chosen and a sense was never practised
- **THEN** it can be asked in Cards or in Fill the gaps

#### Scenario: Passed Cards
- **WHEN** a due sense has 6, no extra repetitions are set, and it is not learned
- **THEN** it is in the portion of Fill the gaps and not of Cards

#### Scenario: Fallen back
- **WHEN** a sense with 6 is failed in Fill the gaps
- **THEN** it has 4 and Cards can ask it again

### Requirement: Practice day per exercise
The system SHALL keep the next practice day of a sense separately for each exercise. An answer SHALL set the day of its exercise only, and an exercise that has not asked a practised sense SHALL be able to ask it at once. A score of 0 SHALL also bring the other days no later than the next day.

#### Scenario: Both exercises in a day
- **WHEN** a new sense is answered in Cards
- **THEN** Fill the gaps can ask it the same day and Cards cannot

### Requirement: One rise a day
A right answer SHALL change the score, the full answers in a row and the extra repetitions only when it is the first scored answer of the sense that day. A later right answer SHALL only set the practice day, and the card SHALL say beforehand that the points are already counted. A score of 0 in a portion SHALL count even then.

#### Scenario: Second exercise
- **WHEN** a new sense is typed right in Cards and then in Fill the gaps the same day
- **THEN** it has 2

#### Scenario: Mistake after a right answer
- **WHEN** a sense rises to 6 in Cards and is failed in Fill the gaps the same day
- **THEN** it has 4 and returns the next day

### Requirement: Next words
When an exercise has neither a portion nor another portion to offer, the practice screen SHALL say in how many days its next words come, if any will.

#### Scenario: Done for today
- **WHEN** every word was answered right at once in Cards today
- **THEN** Cards says that the next words come in 2 days

## MODIFIED Requirements

### Requirement: Practice screen
The system SHALL provide a "Practice" item in the drawer that opens a screen listing the chosen exercises of the active language, each with today's progress, a start action and a settings action, with a learning goal action and a control check action. These settings SHALL NOT be part of Settings.

#### Scenario: Open practice
- **WHEN** the user taps "Practice" in the drawer
- **THEN** "Cards" is shown with today's progress, such as "4 of 10"

### Requirement: Progress per sense
The system SHALL keep progress from 0 to 10 for each sense, shared by all exercise types. A score of 1 SHALL add 2 and 0.5 SHALL add 1, within the ceiling. A score of 0 SHALL remove 4 in Cards and 2 in Fill the gaps, never going below 0.

#### Scenario: Forgotten translation
- **WHEN** a sense with 6 is scored 0 in Cards
- **THEN** it has 2

#### Scenario: Missed in context
- **WHEN** a sense with 6 is scored 0 in Fill the gaps
- **THEN** it has 4

#### Scenario: Another exercise
- **WHEN** a sense reaches 6 in Cards
- **THEN** it has 6 in Fill the gaps too

### Requirement: Growing intervals
After a right answer the system SHALL set the next practice day of the sense in that exercise from the whole part of half its score: 0 gives 1 day, 1 gives 2, 2 gives 4, 3 gives 9, 4 and 5 give 21 days. After a score of 0 the sense SHALL be due the next day.

#### Scenario: Half point
- **WHEN** a sense moves from 4 to 5
- **THEN** it returns in 4 days

#### Scenario: Failed at a high score
- **WHEN** a sense with 8 is scored 0 in Fill the gaps
- **THEN** it has 6 and returns the next day

### Requirement: Learned words
A sense SHALL be learned when its score reaches the goal of its language, its last two scored answers were both 1, and, at the goal, its extra repetitions are done. A learned sense SHALL leave regular portions.

#### Scenario: Helped answers only
- **WHEN** a sense reaches the goal with scores of 0.5
- **THEN** it is not learned and keeps returning

#### Scenario: Cards with a higher goal
- **WHEN** the goal is 8 and a sense is typed right in Cards any number of times
- **THEN** it has at most 6 and is not learned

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
- **WHEN** a learned sense with 8 is scored 0 in a check in Cards
- **THEN** it has 4 and returns as a sense being learned

### Requirement: Extra practice
The system SHALL let the user at any time take another portion of due and new words, scored as usual, or repeat words already practised, picked at random. A repeat SHALL NOT change progress or practice days, whatever the score.

#### Scenario: Cramming
- **WHEN** the user types a word correctly five times in repeats
- **THEN** its points and next practice day are unchanged

#### Scenario: Forgotten in a repeat
- **WHEN** a word is scored 0 in a repeat
- **THEN** its points and next practice day are unchanged
