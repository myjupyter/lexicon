# Spec Delta

## MODIFIED Requirements

### Requirement: Explicit submission
The system SHALL start an analysis only when the user explicitly submits the input (keyboard action or the Analyze button), never while the user is typing.

#### Scenario: Typing does not send requests
- **WHEN** the user types "thorough" letter by letter without submitting
- **THEN** no analysis request is sent

#### Scenario: Submit sends one request
- **WHEN** the user presses the keyboard action or the Analyze button
- **THEN** exactly one enrichment is queued for the trimmed input

### Requirement: Input classification
The system SHALL classify the input as ok, misspelled, wrong language, or not a word, and SHALL produce entry content only for ok. Other results SHALL be shown on the saved word as needing the user.

#### Scenario: Misspelled word
- **WHEN** the user submits "recieve"
- **THEN** the word is marked with the suggestion "receive" and gets no entry content

#### Scenario: Accept suggestion
- **WHEN** the user accepts the suggestion "receive"
- **THEN** the word becomes "receive" and is queued again

#### Scenario: Wrong language
- **WHEN** the user submits "привет" while studying English
- **THEN** the word is marked as not an English word and gets no entry content

#### Scenario: Not a word
- **WHEN** the user submits "asdfg"
- **THEN** the word is marked as not a word and gets no entry content

#### Scenario: Inflected form and expressions are accepted
- **WHEN** the user submits "ran" or "give up"
- **THEN** the input is classified as ok and analysed

### Requirement: Entry structure
For valid input, the system SHALL produce a lemma and 1 to 6 part-of-speech groups, most common first. Each group has an IPA transcription and 1 to 6 senses ordered by frequency. Each sense has a part of speech from its group, a meaning and grammar notes in the native language, and 2 to 3 examples in the studied language.

#### Scenario: Inflected form resolves to lemma
- **WHEN** the user submits "ran"
- **THEN** the entry has lemma "run" and a verb group with a transcription in slashes

#### Scenario: Explanations in native language
- **WHEN** the native language is Russian
- **THEN** every meaning and grammar note is written in Russian and every example sentence is in English

#### Scenario: Pronunciation differs by part of speech
- **WHEN** the user submits "record"
- **THEN** the noun group and the verb group show different transcriptions

#### Scenario: Too many senses
- **WHEN** the model returns more than 6 senses for a group
- **THEN** the first 6 are kept without another request

### Requirement: Non-retryable errors
The system SHALL NOT immediately repeat a request that failed because of an invalid key, rate limit, unsupported region, no network, a safety block, or a provider server error, and SHALL report the reason.

#### Scenario: Invalid key
- **WHEN** the provider rejects the API key
- **THEN** the user is told the key is invalid and offered to open settings

#### Scenario: Rate limit
- **WHEN** the provider reports that the rate or quota limit is exceeded
- **THEN** the word stays waiting and the request is not repeated before one minute has passed

#### Scenario: Region not supported
- **WHEN** the provider reports that the user's location is not supported
- **THEN** the user is told Gemini is unavailable in their region

#### Scenario: No network
- **WHEN** the device has no connection
- **THEN** the word stays waiting and is marked as needing an internet connection

### Requirement: Missing API key
The system SHALL NOT send an analysis request when no API key is configured, SHALL keep the word waiting, and SHALL direct the user to settings.

#### Scenario: Add word without key
- **WHEN** no API key is stored and the user submits a word
- **THEN** the word is saved and the user is offered to open settings
