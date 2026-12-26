# Spec Delta

## MODIFIED Requirements

### Requirement: Input classification
The system SHALL classify the input as ok, misspelled, wrong language, or not a word against the word's studied language, and SHALL produce entry content only for ok. Other results SHALL be shown on the saved word as needing the user.

#### Scenario: Misspelled word
- **WHEN** the user submits "recieve"
- **THEN** the word is marked with the suggestion "receive" and gets no entry content

#### Scenario: Accept suggestion
- **WHEN** the user accepts the suggestion "receive"
- **THEN** the word becomes "receive" and is queued again

#### Scenario: Wrong language
- **WHEN** the user submits "привет" while studying English
- **THEN** the word is marked as not an English word and gets no entry content

#### Scenario: Wrong language while studying French
- **WHEN** the user submits "through" while studying French
- **THEN** the word is marked as not a French word and gets no entry content

#### Scenario: Missing French accents
- **WHEN** the user submits "ecole" while studying French
- **THEN** the word is marked with the suggestion "école"

#### Scenario: French elided article
- **WHEN** the user submits "l'école" while studying French
- **THEN** the input is classified as ok with lemma "école"

#### Scenario: Not a word
- **WHEN** the user submits "asdfg"
- **THEN** the word is marked as not a word and gets no entry content

#### Scenario: Inflected form and expressions are accepted
- **WHEN** the user submits "ran" or "give up"
- **THEN** the input is classified as ok and analysed

## ADDED Requirements

### Requirement: Pronunciation per studied language
The system SHALL request transcriptions in General American for English words and in standard French for French words.

#### Scenario: French transcription
- **WHEN** a French word is analysed
- **THEN** its groups carry the standard French pronunciation in slashes
