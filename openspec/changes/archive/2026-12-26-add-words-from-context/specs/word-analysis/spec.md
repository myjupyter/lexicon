# Spec Delta

## ADDED Requirements

### Requirement: Word check with a text
When a word was saved from a text, the system SHALL check it together with that text, SHALL resolve it to the word used there without asking the user, and SHALL keep the other words with the same spelling available to add from the card.

#### Scenario: Text decides
- **WHEN** "suis" is selected in "Je suis fatigué" while studying French
- **THEN** the card "être" is filled without a choice and "suivre" can be added from it

#### Scenario: Expression in another form
- **WHEN** "gave up" is selected in "He gave it up"
- **THEN** the word is analysed with lemma "give up"

#### Scenario: Text does not decide
- **WHEN** the text fits more than one of the words
- **THEN** the user is asked to choose
