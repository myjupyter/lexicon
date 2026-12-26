# language-profiles Specification

## Purpose

Defines what each studied language has, such as its parts of speech, genders, forms, and tenses, so that analysis and screens follow the rules of that language.

## Requirements

### Requirement: Parts of speech per language
The system SHALL offer the model only the parts of speech of the word's studied language, and SHALL treat a response naming any other as invalid. English SHALL have phrasal verbs; French SHALL NOT.

#### Scenario: English phrasal verb
- **WHEN** "give up" is added while studying English
- **THEN** it is a phrasal verb

#### Scenario: French verb with a preposition
- **WHEN** "penser à" is added while studying French
- **THEN** it is a verb with lemma "penser à"

#### Scenario: Part of speech the language does not have
- **WHEN** the model returns a phrasal verb for a French word
- **THEN** nothing from the response is saved and the step is retried once

### Requirement: Grammar follows the language
The system SHALL request and show only the genders, attributes, and forms that the studied language defines for a part of speech.

#### Scenario: Language without noun gender
- **WHEN** an English noun is analysed
- **THEN** no gender is requested or shown

#### Scenario: French verb details
- **WHEN** a French verb is filled
- **THEN** its auxiliary is requested and no English verb form is

### Requirement: Words saved earlier
The system SHALL keep showing a saved word whose part of speech or attribute its language no longer offers.

#### Scenario: French word saved as a phrasal verb
- **WHEN** the user opens a French word saved earlier as a phrasal verb
- **THEN** its card is shown with its meanings
