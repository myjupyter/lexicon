# Spec Delta

## ADDED Requirements

### Requirement: Words spelled alike
For valid input, the system SHALL report every distinct commonly used word behind the spelling, up to 4, each with its lemma and a short hint in the native language. Different meanings of one word SHALL NOT be reported as different words.

#### Scenario: Different forms
- **WHEN** the user submits "lie" while studying English
- **THEN** two variants are reported, the one meaning to rest and the one meaning to say untruths

#### Scenario: Different lemmas
- **WHEN** the user submits "suis" while studying French
- **THEN** variants with lemmas "être" and "suivre" are reported

#### Scenario: Many meanings of one word
- **WHEN** the user submits "run"
- **THEN** one variant is reported

### Requirement: French noun gender
The system SHALL determine the gender of every French noun group during the word check.

#### Scenario: Gender distinguishes words
- **WHEN** the user submits "tour" while studying French
- **THEN** the masculine and the feminine noun are reported as separate variants with their genders
