# word-analysis Specification

## Purpose

Turns a word or short expression entered by the user into a validated, structured learner's dictionary entry by calling an AI model with the user's own API key, and reports every failure in user-facing terms.

## Requirements

### Requirement: Explicit submission
The system SHALL start an analysis only when the user explicitly submits the input (keyboard action or the Analyze button), never while the user is typing.

#### Scenario: Typing does not send requests
- **WHEN** the user types "thorough" letter by letter without submitting
- **THEN** no analysis request is sent

#### Scenario: Submit sends one request
- **WHEN** the user presses the keyboard action or the Analyze button
- **THEN** exactly one enrichment is queued for the trimmed input

### Requirement: Input limits
The system SHALL reject empty input and input longer than 60 characters before any request is sent.

#### Scenario: Empty input
- **WHEN** the user submits only spaces
- **THEN** no request is sent and the Analyze action stays unavailable

#### Scenario: Too long input
- **WHEN** the user submits 61 characters
- **THEN** no request is sent and the user is told the input is too long

### Requirement: Input classification
The system SHALL classify the input as ok, misspelled, wrong language, or not a word against the word's studied language, and SHALL produce entry content only for ok. Other results SHALL be shown on the saved word as needing the user.

#### Scenario: Misspelled word
- **WHEN** the user submits "recieve"
- **THEN** the word is marked with the suggestion "receive" and gets no entry content

#### Scenario: Accept suggestion
- **WHEN** the user accepts the suggestion "receive"
- **THEN** the word becomes "receive" and is queued again

#### Scenario: Wrong language
- **WHEN** the user submits "привет" while studying English
- **THEN** the word is marked as not an English word and gets no entry content

#### Scenario: Wrong language while studying French
- **WHEN** the user submits "through" while studying French
- **THEN** the word is marked as not a French word and gets no entry content

#### Scenario: Missing French accents
- **WHEN** the user submits "ecole" while studying French
- **THEN** the word is marked with the suggestion "école"

#### Scenario: French elided article
- **WHEN** the user submits "l'école" while studying French
- **THEN** the input is classified as ok with lemma "école"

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
The system SHALL NOT immediately repeat a request that failed because of an invalid key or missing credit, an unavailable model, rate limit, unsupported region, no network, a safety block, or a provider server error, and SHALL report the reason.

#### Scenario: Invalid key
- **WHEN** the provider rejects the API key or reports that payment is required
- **THEN** the user is told the key is invalid or the balance has no money, and is offered to open settings

#### Scenario: Unavailable model
- **WHEN** the provider reports that the chosen model does not exist
- **THEN** the user is told the model is unavailable and is offered to open settings

#### Scenario: Rate limit
- **WHEN** the provider reports that the rate or quota limit is exceeded
- **THEN** the word stays waiting and the request is not repeated before one minute has passed

#### Scenario: Region not supported
- **WHEN** the provider reports that the user's location is not supported
- **THEN** the user is told the AI provider is unavailable in their region

#### Scenario: No network
- **WHEN** the device has no connection
- **THEN** the word stays waiting and is marked as needing an internet connection

### Requirement: Missing API key
The system SHALL NOT send an analysis request while AI is not set up, SHALL keep the word waiting, and SHALL direct the user to settings.

#### Scenario: Add word without key
- **WHEN** a required key is not stored and the user submits a word
- **THEN** the word is saved and the user is offered to open settings

#### Scenario: Add word without a model
- **WHEN** no model is chosen and the user submits a word
- **THEN** the word is saved and the user is offered to open settings

### Requirement: Direct, private requests
The system SHALL send analysis requests directly from the device to the provider, using only the user's key, and SHALL NOT include the key in request URLs or logs.

#### Scenario: Key transport
- **WHEN** any provider request is sent
- **THEN** the key is sent in a request header, not in the URL

### Requirement: Pronunciation per studied language
The system SHALL request transcriptions in General American for English words and in standard French for French words.

#### Scenario: French transcription
- **WHEN** a French word is analysed
- **THEN** its groups carry the standard French pronunciation in slashes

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

### Requirement: Word check with a text
When a word was saved from a text, the system SHALL check it together with that text, SHALL resolve it to the word used there without asking the user, and SHALL keep the other words with the same spelling available to add from the card.

#### Scenario: Text decides
- **WHEN** "suis" is selected in "Je suis fatigué" while studying French
- **THEN** the card "être" is filled without a choice and "suivre" can be added from it

#### Scenario: Expression in another form
- **WHEN** "gave up" is selected in "He gave it up"
- **THEN** the word is analysed with lemma "give up"

#### Scenario: Text does not decide
- **WHEN** the text fits more than one of the words
- **THEN** the user is asked to choose
