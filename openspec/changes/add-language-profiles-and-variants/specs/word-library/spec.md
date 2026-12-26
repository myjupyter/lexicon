# Spec Delta

## ADDED Requirements

### Requirement: Choose between words spelled alike
When several variants are reported, the card SHALL list them with lemma, hint, parts of speech and gender, and SHALL let the user select one or more and confirm. The list row SHALL show that a choice is needed.

#### Scenario: Same lemma
- **WHEN** the user selects both variants of "tour"
- **THEN** one card "tour" holds the groups of both

#### Scenario: Different lemmas
- **WHEN** the user selects "être" and "suivre" for "suis"
- **THEN** two words are saved and filled

#### Scenario: Nothing selected
- **WHEN** no variant is selected
- **THEN** the choice cannot be confirmed

#### Scenario: Selected lemma already saved
- **WHEN** "être" is saved and the user selects "être" and "suivre"
- **THEN** only "suivre" is added and the user is told "être" is already saved

#### Scenario: Every selected lemma already saved
- **WHEN** all selected lemmas are saved
- **THEN** the new word is removed and an existing card opens with a notice

### Requirement: Add a variant later
The card SHALL offer the unselected variants that share its lemma and SHALL let the user add any of them.

#### Scenario: Add the other noun
- **WHEN** only "le tour" was selected and the user adds "la tour" from the card
- **THEN** its groups appear on the card and are filled, and the filled groups are unchanged

## MODIFIED Requirements

### Requirement: One part of speech at a time
The system SHALL show the senses of one part-of-speech group at a time and SHALL let the user switch between the groups of a word, starting with the first.

#### Scenario: Switching groups
- **WHEN** the user opens a word with a verb and a noun group and taps "Noun"
- **THEN** only the noun transcription and senses are shown

#### Scenario: Same part of speech twice
- **WHEN** a word has two noun groups pronounced differently
- **THEN** their tabs can be told apart by transcription

#### Scenario: Same part of speech and pronunciation
- **WHEN** a word has two groups with the same part of speech and transcription
- **THEN** their tabs can be told apart by gender or hint

#### Scenario: Single group
- **WHEN** a word has one group
- **THEN** its part of speech is shown without tabs
