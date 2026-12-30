# Spec Delta

## MODIFIED Requirements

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
