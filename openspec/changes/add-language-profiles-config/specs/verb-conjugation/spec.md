# Spec Delta

## ADDED Requirements

### Requirement: French verbs with a preposition
The system SHALL keep the preposition or complement of a French verb after the verb in every tense, simple and compound.

#### Scenario: Preposition in a compound tense
- **WHEN** the user opens the conjugation of "penser à"
- **THEN** the present shows "pense à" and the passé composé "j'ai pensé à" for "je"

#### Scenario: Pronominal verb with a preposition
- **WHEN** the user opens the conjugation of "se souvenir de"
- **THEN** the passé composé shows "me suis souvenu(e) de" for "je"
