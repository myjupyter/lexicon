# word-grammar Specification

## Purpose

Collects and shows how a word changes and behaves grammatically, according to its studied language and part of speech.

## Requirements

### Requirement: Details per language and part of speech
The system SHALL collect the attributes and forms defined for the word's language and part of speech: for verbs, nouns, and adjectives in English and French, and for phrasal verbs in English. Other parts of speech SHALL get none, and no request SHALL be sent for them.

#### Scenario: English irregular verb
- **WHEN** "go" is filled
- **THEN** its verb group is irregular with past "went" and past participle "gone"

#### Scenario: English phrasal verb
- **WHEN** "give up" is filled
- **THEN** its phrasal verb group has past "gave up" and past participle "given up"

#### Scenario: French noun
- **WHEN** "cheval" is filled
- **THEN** its noun group has plural "chevaux"

#### Scenario: French adjective
- **WHEN** "beau" is filled
- **THEN** its adjective group has the masculine and feminine forms, singular and plural

#### Scenario: Adverb
- **WHEN** a word has only an adverb group
- **THEN** no details request is sent

### Requirement: Missing forms
A form that does not exist for the word SHALL be left out and SHALL NOT make the response invalid.

#### Scenario: Uncountable noun
- **WHEN** "advice" is filled
- **THEN** it is uncountable and no plural is shown

### Requirement: Details validation
The system SHALL treat a details response as invalid when an attribute is missing or has a value outside its defined list.

#### Scenario: Unknown value
- **WHEN** the model returns an auxiliary other than the defined values
- **THEN** nothing from the response is saved and the step is retried once

### Requirement: Details are filled after meanings
The system SHALL request details only after the meanings of all groups are saved.

#### Scenario: Details fail
- **WHEN** a details step fails
- **THEN** every meaning is still shown and the word is marked unfinished with a Retry action

### Requirement: Transcription and examples per form
Each collected form SHALL have a transcription and 2 or 3 example sentences using it, translated when the native language differs from the studied one.

#### Scenario: Past of an irregular verb
- **WHEN** "go" is filled
- **THEN** "went" has its transcription and examples that use it

### Requirement: Details on the card
The card SHALL let the user switch the selected group between its meanings and its details. The details SHALL show a table of attributes and labelled forms, followed by each form with its transcription and examples. A group without details SHALL offer no switch. A group that offers conjugation SHALL offer no switch and SHALL show its attributes beside the conjugation action.

#### Scenario: Opening a card
- **WHEN** the user opens a word
- **THEN** its meanings are shown and the details are one tap away

#### Scenario: Switching groups
- **WHEN** the user switches from the verb tab to the noun tab
- **THEN** noun details replace verb details

#### Scenario: Word saved earlier
- **WHEN** the user opens a word filled before details existed
- **THEN** the card shows its meanings without a details switch

#### Scenario: Conjugable verb
- **WHEN** the user opens "go"
- **THEN** its meanings are shown with "irregular" beside the conjugation action and no details switch
