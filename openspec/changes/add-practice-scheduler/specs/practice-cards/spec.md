# Spec Delta

## Purpose

The card exercise: the user recalls a word of the studied language from its meaning, with optional help that lowers the score.

## ADDED Requirements

### Requirement: Card question
A card SHALL show the translations, or the meaning when there are none, and the part of speech of one sense of the word: the sense marked in a saved text if any, otherwise the first. It SHALL NOT show the word itself.

#### Scenario: No translations
- **WHEN** the native language equals the studied one
- **THEN** the meaning is shown with occurrences of the word hidden

### Requirement: Typed answer
The user SHALL be able to type the word and check it, any number of times. Case, surrounding spaces and apostrophe style SHALL be ignored. A correct answer without help SHALL score 1.

#### Scenario: Typo
- **WHEN** the typed word is wrong
- **THEN** the card says so, keeps the input, and scores nothing yet

### Requirement: French spelling leniency
A French answer with a leading article SHALL be accepted as if without it. An answer that differs only in diacritics SHALL be accepted with a score of 0.5.

#### Scenario: Missing accent
- **WHEN** the user types "ecole" for "école"
- **THEN** it is accepted with 0.5 and the correct spelling is shown

### Requirement: Letter hints
The system SHALL offer up to three hints, each revealing the first letter not yet typed correctly, never more than half of the word's letters. A correct answer after a hint SHALL score 0.5.

#### Scenario: Short word
- **WHEN** the word has four letters
- **THEN** at most two hints are offered

### Requirement: Choose from words
The system SHALL offer a choice of up to eight words containing the answer, taken from saved words of the same language, preferring the same part of speech and revealed letters. A right choice SHALL score 0.5 and a wrong one 0. With fewer than four words the choice SHALL NOT be offered.

#### Scenario: Wrong choice
- **WHEN** the user picks another word
- **THEN** the answer is shown and the card scores 0

#### Scenario: Small library
- **WHEN** the language has three saved words
- **THEN** no choice is offered

### Requirement: Show the answer
The user SHALL be able to reveal the answer, which SHALL score 0.

#### Scenario: Reveal
- **WHEN** the user taps "Show answer"
- **THEN** the word and its transcription are shown and the card scores 0

### Requirement: Session flow
Each answer SHALL be saved as soon as it is scored. After the last card the session SHALL show how many words scored 1, 0.5 and 0. Cards SHALL work without a network connection.

#### Scenario: Offline
- **WHEN** the device is offline
- **THEN** a session runs and progress is saved
