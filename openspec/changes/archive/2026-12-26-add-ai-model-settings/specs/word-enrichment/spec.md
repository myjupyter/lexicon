# Spec Delta

## ADDED Requirements

### Requirement: Chosen model
The system SHALL send every enrichment request to the model chosen at the time of the request.

#### Scenario: Model changed while words wait
- **WHEN** the user chooses another model while a word is unfinished
- **THEN** its remaining steps use the new model and finished steps are kept

## MODIFIED Requirements

### Requirement: Failure of every word
The system SHALL pause the queue and leave words waiting when the failure would affect every word: no network, rate or quota limit, missing or invalid key, missing credit, unavailable model, unsupported region, or provider server error.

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

### Requirement: Resumption
The system SHALL resume waiting work when a word is added, the app starts or returns to the foreground, the network is restored, a key is saved, a model is chosen, or a connection check succeeds.

#### Scenario: Network restored
- **WHEN** words are waiting because the device was offline and the network returns while the app is open
- **THEN** they are filled without any user action

#### Scenario: Balance topped up
- **WHEN** words are waiting for lack of credit and a connection check succeeds
- **THEN** they are filled without any other action
