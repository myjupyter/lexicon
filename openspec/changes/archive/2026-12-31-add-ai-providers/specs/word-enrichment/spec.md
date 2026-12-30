# Spec Delta

## MODIFIED Requirements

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

### Requirement: Stop notice
The system SHALL show an in-app notice with the reason when the queue pauses and needs the user's attention.

#### Scenario: Quota exhausted
- **WHEN** the queue stays paused because of the rate limit
- **THEN** a notice says that words could not be completed and why

#### Scenario: Missing key
- **WHEN** words are waiting and AI is not set up
- **THEN** the notice asks to set up AI and offers to open settings
