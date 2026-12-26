# Spec Delta

## MODIFIED Requirements

### Requirement: Duplicate prevention
The system SHALL NOT keep a second word with the same lemma (case-insensitive) in the same studied language. When the input matches a saved word of that language it SHALL open that word; when an analysed lemma matches one, it SHALL remove the new word and tell the user.

#### Scenario: Same word entered again
- **WHEN** "Run" is saved and the user submits "run"
- **THEN** no request is sent and the existing "run" card opens with a notice

#### Scenario: Inflected form of saved word
- **WHEN** "run" is saved and the user submits "ran"
- **THEN** after the check the new "ran" word is removed and a notice says "run" is already saved

#### Scenario: Same spelling in another language
- **WHEN** "pain" is saved in English and the user adds "pain" in French
- **THEN** a French "pain" is saved and both are kept

#### Scenario: Accented capitals
- **WHEN** "école" is saved and the user submits "École"
- **THEN** the existing card opens

### Requirement: Word list
The system SHALL list the saved words of the active language newest first. Each row SHALL show the lemma (the entered word until known), the first group's transcription, a short preview from the first senses, and a mark when the word is not finished.

#### Scenario: Ordering
- **WHEN** the user saved "run" and then "receive"
- **THEN** "receive" is listed above "run"

#### Scenario: Only the active language
- **WHEN** words are saved in both languages and French is active
- **THEN** only French words are listed

#### Scenario: Preview without translations
- **WHEN** a word was saved with English as the native language
- **THEN** its row previews the beginning of its first meaning

#### Scenario: Empty library
- **WHEN** no words are saved in the active language
- **THEN** the list shows a hint to tap the add button to add the first word

#### Scenario: Unfinished word
- **WHEN** a word is waiting, running, failed, or needs the user
- **THEN** its row shows that state and updates without reopening the screen

### Requirement: Accent of transcriptions
The system SHALL label the transcription on the card with the accent of the word's language: US for English and FR for French.

#### Scenario: Labelled transcription
- **WHEN** the user views a part-of-speech group of an English word
- **THEN** its transcription is marked "US"

#### Scenario: French word
- **WHEN** the user views a part-of-speech group of a French word
- **THEN** its transcription is marked "FR"
