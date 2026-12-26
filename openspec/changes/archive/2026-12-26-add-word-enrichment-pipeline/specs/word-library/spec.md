# Spec Delta

## ADDED Requirements

### Requirement: Save on submission
The system SHALL save a word as soon as it is submitted, close the add flow, and show the word in the list, without waiting for any request.

#### Scenario: Add while offline
- **WHEN** the device is offline and the user submits "run"
- **THEN** the sheet closes and "run" is listed as waiting

## MODIFIED Requirements

### Requirement: Duplicate prevention
The system SHALL NOT keep a second word with the same lemma (case-insensitive). When the input matches a saved word it SHALL open that word; when an analysed lemma matches one, it SHALL remove the new word and tell the user.

#### Scenario: Same word entered again
- **WHEN** "Run" is saved and the user submits "run"
- **THEN** no request is sent and the existing "run" card opens with a notice

#### Scenario: Inflected form of saved word
- **WHEN** "run" is saved and the user submits "ran"
- **THEN** after the check the new "ran" word is removed and a notice says "run" is already saved

### Requirement: Word list
The system SHALL list saved words newest first. Each row SHALL show the lemma (the entered word until known), the first group's transcription, a short preview from the first senses, and a mark when the word is not finished.

#### Scenario: Ordering
- **WHEN** the user saved "run" and then "receive"
- **THEN** "receive" is listed above "run"

#### Scenario: Preview without translations
- **WHEN** a word was saved with English as the native language
- **THEN** its row previews the beginning of its first meaning

#### Scenario: Empty library
- **WHEN** no words are saved
- **THEN** the list shows a hint to tap the add button to add the first word

#### Scenario: Unfinished word
- **WHEN** a word is waiting, running, failed, or needs the user
- **THEN** its row shows that state and updates without reopening the screen

### Requirement: Word details
The system SHALL show the card with what is ready: lemma, the entered form when it differs, and each part-of-speech group with its transcription and senses (translations, meaning, grammar notes, examples), plus the state of anything unfinished.

#### Scenario: Entered form differs
- **WHEN** the user opens a word entered as "ran"
- **THEN** the card shows lemma "run" and notes that it was entered as "ran"

#### Scenario: Missing optional parts are hidden
- **WHEN** a sense has no translations or empty grammar notes
- **THEN** those parts are not shown

#### Scenario: Group still waiting
- **WHEN** the user opens a word with one filled group and one unfinished group
- **THEN** the filled group is shown and the other shows its state

## REMOVED Requirements

### Requirement: Save on successful analysis
**Reason**: Words are now saved before analysis.
**Migration**: Replaced by "Save on submission".

### Requirement: Add flow cannot be dismissed mid-request
**Reason**: The add flow no longer waits for a request.
**Migration**: Progress is shown in the list and details.
