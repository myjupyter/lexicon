# Spec Delta

## MODIFIED Requirements

### Requirement: Native language
The system SHALL let the user choose Russian or English as the native language, with Russian as the default, and SHALL persist the choice.

#### Scenario: Default
- **WHEN** the app is launched for the first time
- **THEN** the native language is Russian

#### Scenario: Change and persist
- **WHEN** the user selects English and restarts the app
- **THEN** the native language is still English

#### Scenario: Applies to new analyses only
- **WHEN** the user changes the native language
- **THEN** newly added words use the new language and saved words stay unchanged

#### Scenario: Unfinished word keeps its language
- **WHEN** the language is changed while a word is unfinished
- **THEN** the rest of that word is written in the language chosen when it was added

### Requirement: Remove API key
The system SHALL let the user remove the stored API key.

#### Scenario: Remove
- **WHEN** the user removes the key
- **THEN** the key is deleted from the device and words added afterwards wait for a key
