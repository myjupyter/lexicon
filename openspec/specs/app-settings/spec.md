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
- **THEN** the key is not saved and the user is told the key is invalid or the balance has no money

#### Scenario: Region not supported
- **WHEN** the provider reports that the user's location is not supported
- **THEN** the key is not saved and the user is told Gemini is unavailable in their region

#### Scenario: No network during check
- **WHEN** the device is offline while saving a key
- **THEN** the key is not saved and the user is told a connection is needed to verify it

### Requirement: Key validation does not use generation quota
The system SHALL verify a key being saved with a request that does not consume the user's generation quota. Only the connection check the user starts SHALL send a generation request.

#### Scenario: Verification request
- **WHEN** a key is being saved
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
The system SHALL show on the AI model screen a link explaining how to get a Gemini API key and a notice that on the free tier Google may use requests to improve its models.

#### Scenario: Guidance visible
- **WHEN** the user views the AI model screen
- **THEN** a "How to get a key" link and the free-tier data notice are shown

### Requirement: AI model screen
The system SHALL provide an AI model screen, reachable from settings, that shows the provider (Google Gemini), the API key, the chosen model, and a connection check.

#### Scenario: Open from settings
- **WHEN** the user taps "AI model" in settings
- **THEN** the AI model screen opens

#### Scenario: Open from a key or model problem
- **WHEN** the user taps "Open settings" on a notice about the key or the model
- **THEN** the AI model screen opens

### Requirement: Model selection
The system SHALL let the user choose one of the text models the provider lists for the saved key, SHALL persist the choice, and SHALL use `gemini-3.5-flash-lite` until another is chosen.

#### Scenario: Only text models
- **WHEN** the provider lists text, image, speech, and embedding models
- **THEN** only the text models can be chosen

#### Scenario: Change and persist
- **WHEN** the user chooses another model and restarts the app
- **THEN** that model is still chosen

#### Scenario: No key
- **WHEN** no key is saved
- **THEN** the chosen model is shown and the list cannot be opened

#### Scenario: List cannot be loaded
- **WHEN** the model list request fails
- **THEN** the chosen model is kept, the reason is shown, and the user can try again

#### Scenario: Chosen model no longer listed
- **WHEN** the loaded list does not contain the chosen model
- **THEN** the choice is kept and marked as unavailable

### Requirement: Connection check
The system SHALL let the user check the saved key and chosen model by tapping a button, which sends one minimal generation request, and SHALL show the result.

#### Scenario: Success
- **WHEN** the provider answers the check
- **THEN** the user sees that the connection works

#### Scenario: Key or balance problem
- **WHEN** the provider rejects the key or reports that payment is required
- **THEN** the user is told the key is invalid or the balance has no money

#### Scenario: Other failure
- **WHEN** the check fails because of no network, the request limit, the region, the model, or the provider
- **THEN** the user is told that specific reason

#### Scenario: No key
- **WHEN** no key is saved
- **THEN** the check is not available

#### Scenario: Only on request
- **WHEN** the user opens the screen or saves a key
- **THEN** no check is sent

#### Scenario: Result goes out of date
- **WHEN** the key or the model changes
- **THEN** the previous result is no longer shown
