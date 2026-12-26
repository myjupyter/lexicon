# Spec Delta

## MODIFIED Requirements

### Requirement: One word at a time
The system SHALL run at most one request at a time and SHALL work through waiting words of the studied languages in the order they were added, finishing the steps of one word before starting the next.

#### Scenario: Several words added
- **WHEN** the user adds "run" and then "record" in quick succession
- **THEN** no request for "record" starts until "run" is finished or has stopped

### Requirement: Resumption
The system SHALL resume waiting work when a word is added, the app starts or returns to the foreground, the network is restored, a key is saved, a model is chosen, a connection check succeeds, or a language is added back.

#### Scenario: Network restored
- **WHEN** words are waiting because the device was offline and the network returns while the app is open
- **THEN** they are filled without any user action

#### Scenario: Balance topped up
- **WHEN** words are waiting for lack of credit and a connection check succeeds
- **THEN** they are filled without any other action

#### Scenario: Language added back
- **WHEN** a hidden language with unfinished words is selected again
- **THEN** their missing steps are run

## ADDED Requirements

### Requirement: Hidden languages wait
The system SHALL NOT send requests for words of a hidden language and SHALL keep their unfinished steps waiting. Words of other languages SHALL continue to be processed.

#### Scenario: Hidden with waiting words
- **WHEN** French is hidden while French and English words are waiting
- **THEN** only the English words are processed and the French ones stay waiting

#### Scenario: Hidden during a request
- **WHEN** French is hidden while a request for a French word is running
- **THEN** that result is saved and the word's remaining steps stay waiting
