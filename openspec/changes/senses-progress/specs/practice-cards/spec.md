# Spec Delta

## MODIFIED Requirements

### Requirement: Card question
A card SHALL show the translations, or the meaning when there are none, and the part of speech of one marked sense of the word. It SHALL NOT show the word itself.

#### Scenario: No translations
- **WHEN** the native language equals the studied one
- **THEN** the meaning is shown with occurrences of the word hidden

#### Scenario: Second sense marked
- **WHEN** only the second sense of a word is marked
- **THEN** the card shows that sense
