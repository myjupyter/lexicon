# app-settings Specification

## Purpose

Lets the user configure the language pair used for explanations and manage the Gemini API key that powers word analysis, keeping the key private on the device.

## Requirements

### Requirement: Settings access
The system SHALL provide a settings screen reachable from the word list.

#### Scenario: Open settings
- **WHEN** the user taps the settings icon on the word list
- **THEN** the settings screen opens

### Requirement: Studied language
The system SHALL show English as the studied language and SHALL NOT allow changing it.

#### Scenario: Locked studied language
- **WHEN** the user views settings
- **THEN** the studied language shows English and cannot be changed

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

### Requirement: API key entry with validation
The system SHALL let the user enter or paste a Gemini API key and SHALL check it with the provider before saving. An invalid key SHALL NOT be saved.

#### Scenario: Valid key
- **WHEN** the user enters a key the provider accepts
- **THEN** the key is saved and settings show it as verified, masked except for its last 4 characters

#### Scenario: Invalid key
- **WHEN** the provider rejects the key
- **THEN** the key is not saved and the user is told it is invalid

#### Scenario: Region not supported
- **WHEN** the provider reports that the user's location is not supported
- **THEN** the key is not saved and the user is told Gemini is unavailable in their region

#### Scenario: No network during check
- **WHEN** the device is offline while saving a key
- **THEN** the key is not saved and the user is told a connection is needed to verify it

### Requirement: Key validation does not use generation quota
The system SHALL verify a key with a request that does not consume the user's generation quota.

#### Scenario: Verification request
- **WHEN** a key is being verified
- **THEN** no content generation request is sent

### Requirement: Remove API key
The system SHALL let the user remove the stored API key.

#### Scenario: Remove
- **WHEN** the user removes the key
- **THEN** the key is deleted from the device and words added afterwards wait for a key

### Requirement: Secure key storage
The system SHALL store the API key only in the platform's secure storage on the device and SHALL never display it in full after saving.

#### Scenario: Key at rest
- **WHEN** a key is saved
- **THEN** it is stored in platform secure storage, not in plain preferences or the word database

### Requirement: Key guidance and data notice
The system SHALL show a link explaining how to get a Gemini API key and a notice that on the free tier Google may use requests to improve its models.

#### Scenario: Guidance visible
- **WHEN** the user views the API key section
- **THEN** a "How to get a key" link and the free-tier data notice are shown
