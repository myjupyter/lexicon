# word-library Specification

## Purpose

Keeps the user's analysed words on the device so they can browse them, open a full card, and delete words they no longer need, without a network connection.

## Requirements

### Requirement: Save on successful analysis
The system SHALL save a word only after a successful analysis, and then SHALL close the add flow and open the saved word's details.

#### Scenario: Successful add
- **WHEN** the analysis of "ran" succeeds
- **THEN** a word with lemma "run" is saved, the add sheet closes, and its details open

#### Scenario: Failed analysis saves nothing
- **WHEN** the analysis fails or the input is not ok
- **THEN** nothing is saved and the entered text stays in the field

### Requirement: Add flow cannot be dismissed mid-request
The system SHALL keep the add sheet open and the input locked while an analysis is in progress.

#### Scenario: Swipe during request
- **WHEN** an analysis is running and the user swipes the sheet down
- **THEN** the sheet stays open and shows a progress indicator

### Requirement: Duplicate prevention
The system SHALL NOT save a second word with the same lemma (case-insensitive). When the input or the analysed lemma matches a saved word, it SHALL open the existing word and tell the user it is already saved.

#### Scenario: Same word entered again
- **WHEN** "Run" is saved and the user submits "run"
- **THEN** no request is sent and the existing "run" card opens with a notice

#### Scenario: Inflected form of saved word
- **WHEN** "run" is saved and the user submits "ran"
- **THEN** after analysis the new result is discarded and the existing "run" card opens with a notice

### Requirement: Word list
The system SHALL list saved words newest first. Each row SHALL show the lemma, the transcription, and a short preview: translations of the first senses, or the beginning of the first meaning when there are no translations.

#### Scenario: Ordering
- **WHEN** the user saved "run" and then "receive"
- **THEN** "receive" is listed above "run"

#### Scenario: Preview without translations
- **WHEN** a word was saved with English as the native language
- **THEN** its row previews the beginning of its first meaning

#### Scenario: Empty library
- **WHEN** no words are saved
- **THEN** the list shows a hint to tap the add button to add the first word

### Requirement: Word details
The system SHALL show the full card: lemma, transcription, the entered form when it differs from the lemma, and every sense in order with its part of speech, translations, meaning, grammar notes, and examples with their translations.

#### Scenario: Entered form differs
- **WHEN** the user opens a word entered as "ran"
- **THEN** the card shows lemma "run" and notes that it was entered as "ran"

#### Scenario: Missing optional parts are hidden
- **WHEN** a sense has no translations or empty grammar notes
- **THEN** those parts are not shown

### Requirement: Delete a word
The system SHALL let the user delete a word from its details after confirmation.

#### Scenario: Confirmed delete
- **WHEN** the user taps delete and confirms
- **THEN** the word is removed and the user returns to the list without it

#### Scenario: Cancelled delete
- **WHEN** the user taps delete and cancels
- **THEN** the word stays saved

### Requirement: Offline access
The system SHALL let the user browse the list, open details, and delete words without a network connection.

#### Scenario: Offline browsing
- **WHEN** the device is offline
- **THEN** the list and every saved card open normally

### Requirement: Persistence
Saved words SHALL survive app restarts.

#### Scenario: Restart
- **WHEN** the user saves a word and restarts the app
- **THEN** the word is still in the list
