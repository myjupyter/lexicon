# Spec Delta

## MODIFIED Requirements

### Requirement: Word details
The system SHALL show the card with what is ready: lemma, the entered form when it differs, and the part-of-speech groups with their transcriptions and senses (translations, meaning, grammar notes, examples), plus the state of anything unfinished.

#### Scenario: Entered form differs
- **WHEN** the user opens a word entered as "ran"
- **THEN** the card shows lemma "run" and notes that it was entered as "ran"

#### Scenario: Missing optional parts are hidden
- **WHEN** an expanded sense has no translations or empty grammar notes
- **THEN** those parts are not shown

#### Scenario: Group still waiting
- **WHEN** the user opens a word with one filled group and one unfinished group and selects each in turn
- **THEN** the filled group shows its senses and the other shows its state

## ADDED Requirements

### Requirement: One part of speech at a time
The system SHALL show the senses of one part-of-speech group at a time and SHALL let the user switch between the groups of a word, starting with the first.

#### Scenario: Switching groups
- **WHEN** the user opens a word with a verb and a noun group and taps "Noun"
- **THEN** only the noun transcription and senses are shown

#### Scenario: Same part of speech twice
- **WHEN** a word has two noun groups pronounced differently
- **THEN** their tabs can be told apart by transcription

#### Scenario: Single group
- **WHEN** a word has one group
- **THEN** its part of speech is shown without tabs

### Requirement: Accent of transcriptions
The system SHALL label the transcription on the card as US.

#### Scenario: Labelled transcription
- **WHEN** the user views a part-of-speech group
- **THEN** its transcription is marked "US"

### Requirement: Collapsed senses
The system SHALL show each sense collapsed to its translations and first example sentence, both in full, and SHALL let the user expand and collapse each sense independently to see its meaning, grammar notes and all examples with translations.

#### Scenario: Collapsed sense
- **WHEN** the user views a group with several senses
- **THEN** each shows its translations and first example, without meaning, grammar notes or example translation

#### Scenario: Expansion hint
- **WHEN** the user views a sense
- **THEN** a chevron points down while it is collapsed and up while it is expanded

#### Scenario: Expand and collapse
- **WHEN** the user taps a collapsed sense, then taps it again
- **THEN** its details appear and then disappear, and other senses do not change

#### Scenario: No translations
- **WHEN** a sense has no translations
- **THEN** its collapsed form shows the full meaning and the first example

#### Scenario: Only one sense
- **WHEN** a group has one sense
- **THEN** that sense is shown expanded

#### Scenario: Nothing is remembered
- **WHEN** the user leaves the card and opens it again
- **THEN** the first group is selected and senses are in their initial state
