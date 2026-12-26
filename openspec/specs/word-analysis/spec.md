# word-analysis Specification

## Purpose

Turns a word or short expression entered by the user into a validated, structured learner's dictionary entry by calling an AI model with the user's own API key, and reports every failure in user-facing terms.

## Requirements

### Requirement: Explicit submission
The system SHALL send an analysis request only when the user explicitly submits the input (keyboard action or the Analyze button), never while the user is typing.

#### Scenario: Typing does not send requests
- **WHEN** the user types "thorough" letter by letter without submitting
- **THEN** no analysis request is sent

#### Scenario: Submit sends one request
- **WHEN** the user presses the keyboard action or the Analyze button
- **THEN** exactly one analysis attempt starts for the trimmed input

### Requirement: Input limits
The system SHALL reject empty input and input longer than 60 characters before any request is sent.

#### Scenario: Empty input
- **WHEN** the user submits only spaces
- **THEN** no request is sent and the Analyze action stays unavailable

#### Scenario: Too long input
- **WHEN** the user submits 61 characters
- **THEN** no request is sent and the user is told the input is too long

### Requirement: Input classification
The system SHALL classify the input as ok, misspelled, wrong language, or not a word, and SHALL produce an entry only for ok.

#### Scenario: Misspelled word
- **WHEN** the user submits "recieve"
- **THEN** the system reports a likely misspelling with the suggestion "receive" and saves nothing

#### Scenario: Accept suggestion
- **WHEN** the user accepts the suggestion "receive"
- **THEN** the system starts a new analysis for "receive"

#### Scenario: Wrong language
- **WHEN** the user submits "привет" while studying English
- **THEN** the system reports that the input is not an English word and saves nothing

#### Scenario: Not a word
- **WHEN** the user submits "asdfg"
- **THEN** the system reports that the input is not a word and saves nothing

#### Scenario: Inflected form and expressions are accepted
- **WHEN** the user submits "ran" or "give up"
- **THEN** the input is classified as ok and analysed

### Requirement: Entry structure
For valid input, the system SHALL produce an entry with the lemma, its IPA transcription, and 1 to 5 senses ordered by frequency. Each sense has a part of speech, a meaning and grammar notes in the native language, and 2 to 3 example sentences in the studied language.

#### Scenario: Inflected form resolves to lemma
- **WHEN** the user submits "ran"
- **THEN** the entry has lemma "run", a transcription in slashes, and at least one verb sense

#### Scenario: Explanations in native language
- **WHEN** the native language is Russian
- **THEN** every meaning and grammar note is written in Russian and every example sentence is in English

### Requirement: Translations depend on language pair
The system SHALL include 1 to 3 translations per sense and a translation for every example when the native language differs from the studied language, and SHALL include neither when they are the same.

#### Scenario: Russian native language
- **WHEN** the native language is Russian and the studied language is English
- **THEN** every sense has 1 to 3 Russian translations and every example has a Russian translation

#### Scenario: English native language
- **WHEN** the native language and the studied language are both English
- **THEN** no sense has translations and no example has a translation

### Requirement: Output validation
The system SHALL accept a model response only if it parses and satisfies every structural and content rule of the entry. Invalid results SHALL never be saved or shown as an entry.

#### Scenario: Sense without examples
- **WHEN** the model returns a sense with fewer than 2 examples
- **THEN** the response is treated as invalid

#### Scenario: Unexpected translations
- **WHEN** native and studied languages are the same and the model returns translations
- **THEN** the response is treated as invalid

### Requirement: Automatic retry for invalid output
The system SHALL retry once automatically when the response is empty, truncated, unparseable, or fails validation. If the retry also fails, the system SHALL report invalid model output and offer a manual retry.

#### Scenario: Recovered by auto-retry
- **WHEN** the first response is unparseable and the second is valid
- **THEN** the user receives the entry without seeing an error

#### Scenario: Both attempts invalid
- **WHEN** both attempts return invalid output
- **THEN** the user sees that the model returned an invalid response and a Retry action

#### Scenario: Manual retry
- **WHEN** the user taps Retry
- **THEN** a new analysis starts with its own single automatic retry

### Requirement: Non-retryable errors
The system SHALL report the following errors immediately, without automatic retry: invalid API key, rate limit reached, region not supported, no network, blocked by safety filters, and provider server error.

#### Scenario: Invalid key
- **WHEN** the provider rejects the API key
- **THEN** the user is told the key is invalid and offered to open settings

#### Scenario: Rate limit
- **WHEN** the provider reports that the rate or quota limit is exceeded
- **THEN** the user is told the free limit is reached and to try later

#### Scenario: Region not supported
- **WHEN** the provider reports that the user's location is not supported
- **THEN** the user is told Gemini is unavailable in their region

#### Scenario: No network
- **WHEN** the device has no connection
- **THEN** the user is told that analysis needs an internet connection, with a Retry action

### Requirement: Missing API key
The system SHALL NOT start an analysis when no API key is configured, and SHALL direct the user to settings instead.

#### Scenario: Add word without key
- **WHEN** no API key is stored and the user taps the add button
- **THEN** the user is asked to add a Gemini API key and offered to open settings

### Requirement: Direct, private requests
The system SHALL send analysis requests directly from the device to the provider, using only the user's key, and SHALL NOT include the key in request URLs or logs.

#### Scenario: Key transport
- **WHEN** any provider request is sent
- **THEN** the key is sent in a request header, not in the URL
