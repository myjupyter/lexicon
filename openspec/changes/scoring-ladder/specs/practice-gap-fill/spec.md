# Spec Delta

## MODIFIED Requirements

### Requirement: Typed answer in the sentence form
The user SHALL have three attempts to type the word, SHALL see how many are left, and SHALL be expected to use the form the sentence needs. Spelling SHALL be compared by the rules of the card exercise. A correct answer without help SHALL score 1 on the first attempt and 0.5 on a later one. A third wrong attempt SHALL show the answer and score 0. The right word in a wrong form SHALL NOT spend an attempt.

#### Scenario: Form of the sentence
- **WHEN** the gap needs "ran" and the user types "ran" on the first attempt
- **THEN** the card scores 1

#### Scenario: Right word, wrong form
- **WHEN** the gap needs "ran" and the user types "run"
- **THEN** the card asks to change the form, keeps the number of attempts, and scores nothing yet

#### Scenario: Missing accent
- **WHEN** the answer differs from a French word only in diacritics
- **THEN** it is accepted with 0.5 and the correct spelling is shown

#### Scenario: Out of attempts
- **WHEN** the third typed word is wrong
- **THEN** the word is shown in the sentence and the card scores 0

### Requirement: Preparation before a session
When a session starts, the system SHALL generate a task for each of its words and show a preparation screen meanwhile. The screen SHALL list, in random order, the words that will be tested, each with the part of speech and the translation of the asked sense, or its meaning when it has no translation. The session SHALL begin when the tasks are ready and the user chooses to start.

#### Scenario: Waiting for the model
- **WHEN** the user starts a portion of "borrow" and "run"
- **THEN** both words are listed with their part of speech and translation, a progress indicator is shown, and starting is not yet possible

#### Scenario: Ready
- **WHEN** the tasks are ready
- **THEN** the list stays until the user taps "Start"

#### Scenario: Left during preparation
- **WHEN** the user leaves before the tasks are ready
- **THEN** nothing is scored and the words stay due
