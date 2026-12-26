# verb-conjugation Specification

## Purpose

Shows the full conjugation of a saved verb when the user asks for it, in every tense of its studied language.

## Requirements

### Requirement: Conjugation on demand
The card SHALL offer conjugation for a verb or phrasal verb group that has its forms, and SHALL show all tenses on one screen as tables, in a tab for each mood in French and for each time in English. A table SHALL fit a phone screen in portrait without scrolling. No conjugation SHALL be requested before the user asks. Modal verbs and groups without forms SHALL NOT offer it.

#### Scenario: Not requested automatically
- **WHEN** a French verb is added and filled
- **THEN** no conjugation request is sent

#### Scenario: Modal verb
- **WHEN** the user opens "must"
- **THEN** no conjugation action is shown

### Requirement: Person and transcription
Each table SHALL name the person in its first column and SHALL show the IPA of each form as said with its pronoun. English transcriptions SHALL be built from the saved forms without a request.

#### Scenario: Elided pronoun
- **WHEN** the user opens the present of "aimer"
- **THEN** the row "je" shows "j'aime" with its IPA

### Requirement: French tenses
The system SHALL show the indicative, conditional, subjunctive, and imperative tenses, simple and compound, with subject pronouns. Persons that do not exist SHALL be left out.

#### Scenario: Avoir verb
- **WHEN** the user opens the conjugation of "aimer"
- **THEN** the present starts with "j'aime" and the passé composé with "j'ai aimé"

#### Scenario: Être verb
- **WHEN** the user opens the conjugation of "aller"
- **THEN** compound tenses use être and show agreement, such as "je suis allé(e)"

#### Scenario: Either auxiliary
- **WHEN** a verb takes avoir or être
- **THEN** compound tenses are shown for each, labelled

#### Scenario: Impersonal verb
- **WHEN** the user opens the conjugation of "falloir"
- **THEN** only the existing persons are shown

### Requirement: English tenses
The system SHALL show the present, past, future, and conditional in simple, continuous, perfect, and perfect continuous forms without any request.

#### Scenario: Offline
- **WHEN** the device is offline and the user opens the conjugation of "go"
- **THEN** all tenses are shown, including "she has gone"

#### Scenario: To be
- **WHEN** the user opens the conjugation of "be"
- **THEN** the present shows "I am", "you are", and "she is"

#### Scenario: Phrasal verb
- **WHEN** the user opens the conjugation of "give up"
- **THEN** every tense keeps the particle, such as "she has given up"

### Requirement: Saved conjugation
A fetched conjugation SHALL be saved and shown later without a request.

#### Scenario: Open again offline
- **WHEN** the conjugation was fetched and the user opens it offline
- **THEN** it is shown

### Requirement: Conjugation state
While a conjugation is waiting or has failed, the system SHALL show why and offer Retry after a failure, and SHALL NOT change the state of the word.

#### Scenario: Invalid response
- **WHEN** both attempts return invalid output
- **THEN** the conjugation shows the error with Retry and the word stays finished

### Requirement: French verbs with a preposition
The system SHALL keep the preposition or complement of a French verb after the verb in every tense, simple and compound.

#### Scenario: Preposition in a compound tense
- **WHEN** the user opens the conjugation of "penser à"
- **THEN** the present shows "pense à" and the passé composé "j'ai pensé à" for "je"

#### Scenario: Pronominal verb with a preposition
- **WHEN** the user opens the conjugation of "se souvenir de"
- **THEN** the passé composé shows "me suis souvenu(e) de" for "je"
