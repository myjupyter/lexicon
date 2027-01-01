# Spec Delta

## ADDED Requirements

### Requirement: Card source
The word details SHALL show under the word "AI · <model>" when a language model filled the card, naming the model of the latest fill, and "Added manually" otherwise.

#### Scenario: Filled by a model
- **WHEN** a card is filled by "gpt-4o-mini"
- **THEN** it shows "AI · gpt-4o-mini"

#### Scenario: Not filled
- **WHEN** a word is saved and no model has filled it
- **THEN** it shows "Added manually"
