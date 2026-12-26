# Spec Delta

## MODIFIED Requirements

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
