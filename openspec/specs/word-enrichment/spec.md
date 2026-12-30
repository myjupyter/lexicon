# word-enrichment Specification

## Purpose

Fills saved words with their explanations in the background, keeping the progress on the device so that interrupted work can be finished later.

## Requirements

### Requirement: Explicit enrichment state
The system SHALL persist for each word the state of its enrichment (waiting, running, finished, failed, or needs the user) with the state of every step and the reason it last stopped.

#### Scenario: State survives a restart
- **WHEN** enrichment failed for a word and the app is restarted
- **THEN** the word is still marked unfinished with the same reason

#### Scenario: Interrupted while running
- **WHEN** the app is closed while a step is running
- **THEN** on the next start the step is waiting again and is run again

### Requirement: Stepwise filling
The system SHALL first check the word and determine its part-of-speech groups, then fill each group in a separate step, saving the result of each step as soon as it succeeds.

#### Scenario: Partial entry
- **WHEN** the first of two groups is filled and the second fails
- **THEN** the first group is kept and shown and the second is marked unfinished

#### Scenario: Resume only what is missing
- **WHEN** enrichment of a partly filled word is resumed
- **THEN** no request is sent for the steps that already succeeded

#### Scenario: Waiting for a choice
- **WHEN** the check reports more than one variant
- **THEN** no meanings are requested until the user chooses, and the next waiting word is processed

#### Scenario: Choice survives a restart
- **WHEN** a word waits for a choice and the app is restarted
- **THEN** the same variants are offered and the word is not checked again

### Requirement: One word at a time
The system SHALL run at most one queued request at a time and SHALL work through waiting words of the studied languages in the order they were added, finishing the steps of one word before starting the next. A translation or an exercise the user is waiting for on screen SHALL be requested at once, outside the queue.

#### Scenario: Several words added
- **WHEN** the user adds "run" and then "record" in quick succession
- **THEN** no request for "record" starts until "run" is finished or has stopped

#### Scenario: Requested by the user
- **WHEN** the user asks for a conjugation while words are waiting
- **THEN** it is requested next, after the request already running

#### Scenario: Translation while words wait
- **WHEN** the user confirms a text while words are being filled
- **THEN** its translation is requested without waiting for them

#### Scenario: Exercise while words wait
- **WHEN** the user starts Fill the gaps while words are being filled
- **THEN** its tasks are requested without waiting for them

### Requirement: Failure of one word
The system SHALL mark a word as failed and continue with the next one when the failure concerns only that word: invalid model output or a safety block.

#### Scenario: Blocked word
- **WHEN** the request for the first of two waiting words is blocked
- **THEN** the first word is marked failed and the second is processed

### Requirement: Failure of every word
The system SHALL pause the queue and leave words waiting when the failure would affect every word: no network, rate or quota limit, AI not set up, invalid key, missing credit, unavailable model, unsupported region, or provider server error.

#### Scenario: Offline
- **WHEN** several words are waiting and the device has no network
- **THEN** all of them stay waiting and none is marked failed

#### Scenario: Short rate limit
- **WHEN** the provider reports a rate limit
- **THEN** the system waits and continues by itself

#### Scenario: Lasting rate limit
- **WHEN** the rate limit is still reported after the last attempt
- **THEN** the queue stays paused until another resume trigger

#### Scenario: No credit or unavailable model
- **WHEN** the provider reports that payment is required or the model does not exist
- **THEN** the queue pauses after one attempt and no word is marked failed

### Requirement: Step retry policy
The system SHALL retry a failed step according to a policy set for that step and kind of failure, defining the maximum number of attempts and how the delay between them grows: none, fixed, linear, or exponential.

#### Scenario: Growing delay
- **WHEN** the provider keeps reporting a server error
- **THEN** the step is attempted 4 times with delays of 5, 10, and 20 seconds, and then the queue pauses

#### Scenario: Rate limit delays
- **WHEN** the provider keeps reporting a rate limit
- **THEN** the step is attempted 4 times with delays of 60, 120, and 180 seconds

#### Scenario: Failure that is not retried
- **WHEN** the provider rejects the key
- **THEN** the step is attempted once

#### Scenario: Delay is kept
- **WHEN** another word is added while a step waits for its next attempt
- **THEN** the step is not attempted before the delay has passed

#### Scenario: Attempts start over
- **WHEN** the user taps Retry
- **THEN** the step is attempted at once with a fresh count

### Requirement: Resumption
The system SHALL resume waiting work when a word is added, the app starts or returns to the foreground, the network is restored, a provider or model is chosen, a key or server address is saved, a connection check succeeds, or a language is added back.

#### Scenario: Network restored
- **WHEN** words are waiting because the device was offline and the network returns while the app is open
- **THEN** they are filled without any user action

#### Scenario: Balance topped up
- **WHEN** words are waiting for lack of credit and a connection check succeeds
- **THEN** they are filled without any other action

#### Scenario: Provider switched
- **WHEN** words are waiting and the user chooses a provider that is set up
- **THEN** they are filled without any other action

#### Scenario: Language added back
- **WHEN** a hidden language with unfinished words is selected again
- **THEN** their missing steps are run

### Requirement: Manual retry
The system SHALL let the user retry a failed or paused word.

#### Scenario: Retry a failed word
- **WHEN** the user taps Retry on a failed word
- **THEN** its missing steps are queued again

### Requirement: Stop notice
The system SHALL show an in-app notice with the reason when the queue pauses and needs the user's attention.

#### Scenario: Quota exhausted
- **WHEN** the queue stays paused because of the rate limit
- **THEN** a notice says that words could not be completed and why

#### Scenario: Missing key
- **WHEN** words are waiting and AI is not set up
- **THEN** the notice asks to set up AI and offers to open settings

### Requirement: Removed words
The system SHALL discard the results of work on a word that has been deleted.

#### Scenario: Deleted during a request
- **WHEN** the user deletes a word while its request is running
- **THEN** the word does not reappear and the queue continues

### Requirement: Chosen model
The system SHALL send every enrichment request to the model chosen at the time of the request.

#### Scenario: Model changed while words wait
- **WHEN** the user chooses another model while a word is unfinished
- **THEN** its remaining steps use the new model and finished steps are kept

### Requirement: Hidden languages wait
The system SHALL NOT send requests for words of a hidden language and SHALL keep their unfinished steps waiting. Words of other languages SHALL continue to be processed.

#### Scenario: Hidden with waiting words
- **WHEN** French is hidden while French and English words are waiting
- **THEN** only the English words are processed and the French ones stay waiting

#### Scenario: Hidden during a request
- **WHEN** French is hidden while a request for a French word is running
- **THEN** that result is saved and the word's remaining steps stay waiting
