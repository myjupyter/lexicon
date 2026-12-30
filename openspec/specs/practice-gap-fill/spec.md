# practice-gap-fill Specification

## Purpose

The fill-the-gap exercise: the user learns a word of the studied language by recalling it from a sentence in which it is used.

## Requirements

### Requirement: Fill the gaps exercise
The system SHALL offer "Fill the gaps" on the practice screen as an exercise with its own progress, settings and portions, following the scheduling rules of every exercise.

#### Scenario: Separate progress
- **WHEN** a word has 4 points in Cards and was never practised in Fill the gaps
- **THEN** it is a new word in Fill the gaps

### Requirement: Preparation before a session
When a session starts, the system SHALL generate a task for each of its words and show a preparation screen meanwhile. The screen SHALL list the words that will be tested, in random order and without translations. The session SHALL begin when the tasks are ready and the user chooses to start.

#### Scenario: Waiting for the model
- **WHEN** the user starts a portion of "borrow" and "run"
- **THEN** both words are listed, a progress indicator is shown, and starting is not yet possible

#### Scenario: Ready
- **WHEN** the tasks are ready
- **THEN** the list stays until the user taps "Start"

#### Scenario: Left during preparation
- **WHEN** the user leaves before the tasks are ready
- **THEN** nothing is scored and the words stay due

### Requirement: Preparation failure
When the tasks cannot be generated, the system SHALL show the reason and offer to try again. It SHALL NOT wait for a rate limit to pass by itself, and no progress SHALL change.

#### Scenario: Offline
- **WHEN** the device has no network
- **THEN** the screen says so and offers "Retry"

#### Scenario: No key
- **WHEN** AI is not set up
- **THEN** the screen asks to set up AI and offers to open settings

### Requirement: Unusable tasks
A task SHALL be used only if its sentence has exactly one gap, its answer does not appear elsewhere in the sentence, and it has three options that differ from the answer and from each other. Words without a usable task SHALL be left out of the session, and the user SHALL be told how many.

#### Scenario: One bad task
- **WHEN** one of ten tasks shows the answer next to the gap
- **THEN** the session has nine cards and that word stays due

#### Scenario: No usable task
- **WHEN** no task is usable
- **THEN** it is treated as a preparation failure

### Requirement: Sentences for the sense and level
A sentence SHALL use the word in the sense marked in a saved text if any, otherwise the first. Apart from that word, it SHALL match the user's level of the studied language, or B1 when no level is set. Its context SHALL point to one answer.

#### Scenario: Beginner
- **WHEN** the level is A2 and the word is rare
- **THEN** the rest of the sentence uses A2 language

#### Scenario: Marked sense
- **WHEN** the user marked "run" as "manage" in a saved text
- **THEN** the sentence uses "run" in that meaning

### Requirement: Gap card
A card SHALL show the sentence with the gap and the part of speech. It SHALL NOT show the word or its translation until asked or answered. After the answer it SHALL show the completed sentence, its translation when the native language differs, and the word with its transcription.

#### Scenario: Unanswered card
- **WHEN** a card is shown
- **THEN** the sentence has a blank where the word belongs

#### Scenario: Answered card
- **WHEN** the card is scored
- **THEN** the sentence is shown with the word filled in

### Requirement: Typed answer in the sentence form
The user SHALL be able to type the word and check it, any number of times, and SHALL be expected to use the form the sentence needs. Spelling SHALL be compared by the rules of the card exercise. A correct answer without help SHALL score 1.

#### Scenario: Form of the sentence
- **WHEN** the gap needs "ran" and the user types "ran"
- **THEN** the card scores 1

#### Scenario: Right word, wrong form
- **WHEN** the gap needs "ran" and the user types "run"
- **THEN** the card asks to change the form and scores nothing yet

#### Scenario: Missing accent
- **WHEN** the answer differs from a French word only in diacritics
- **THEN** it is accepted with 0.5 and the correct spelling is shown

### Requirement: Translation help
The user SHALL be able to see the translation of the word in the used sense, or its meaning with the word hidden when there is no translation. A correct typed answer after it SHALL score 0.5.

#### Scenario: Translated then typed
- **WHEN** the user looks at the translation and types the right word
- **THEN** the card scores 0.5

### Requirement: Choice of options
The user SHALL be able to choose among the answer and three options of the same form that do not fit the sentence. A right choice SHALL score 0.5 and a wrong one 0.

#### Scenario: Small library
- **WHEN** the language has one saved word
- **THEN** four options are still offered

#### Scenario: Wrong choice
- **WHEN** the user picks another option
- **THEN** the answer is shown and the card scores 0

### Requirement: Reveal the answer
The user SHALL be able to reveal the answer, which SHALL score 0.

#### Scenario: Reveal
- **WHEN** the user taps "Show answer"
- **THEN** the word is shown in the sentence and the card scores 0

### Requirement: Session flow and summary
Each answer SHALL be saved as soon as it is scored. After preparation, the session SHALL need no network. A word shown again SHALL use the same sentence. After the last card the session SHALL show the same summary as the card exercise.

#### Scenario: Connection lost
- **WHEN** the network drops after the tasks are ready
- **THEN** the session runs to the summary

#### Scenario: Second look
- **WHEN** a word is scored 0
- **THEN** its card returns at the end without a new request
