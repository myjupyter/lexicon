# Spec Delta

## MODIFIED Requirements

### Requirement: Stepwise filling
The system SHALL first check the word and determine its part-of-speech groups, then fill each group in a separate step, saving the result of each step as soon as it succeeds.

#### Scenario: Partial entry
- **WHEN** the first of two groups is filled and the second fails
- **THEN** the first group is kept and shown and the second is marked unfinished

#### Scenario: Resume only what is missing
- **WHEN** enrichment of a partly filled word is resumed
- **THEN** no request is sent for the steps that already succeeded

#### Scenario: Waiting for a choice
- **WHEN** the check reports more than one variant
- **THEN** no meanings are requested until the user chooses, and the next waiting word is processed

#### Scenario: Choice survives a restart
- **WHEN** a word waits for a choice and the app is restarted
- **THEN** the same variants are offered and the word is not checked again
