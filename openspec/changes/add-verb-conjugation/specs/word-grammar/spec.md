# Spec Delta

## MODIFIED Requirements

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

### Requirement: Details on the card
The card SHALL let the user switch the selected group between its meanings and its details. The details SHALL show a table of attributes and labelled forms, followed by each form with its transcription and examples. A group without details SHALL offer no switch. A verb group that offers conjugation SHALL offer no switch and SHALL show its attributes beside the conjugation action.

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
