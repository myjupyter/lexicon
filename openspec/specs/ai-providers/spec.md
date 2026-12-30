# ai-providers Specification

## Purpose

Lets the user decide which AI provider, including a server of their own, powers the app, with the same behavior whichever is chosen.

## Requirements

### Requirement: Provider choice
The system SHALL let the user choose one active provider on the AI model screen: Google Gemini, OpenAI, Anthropic, Mistral, DeepSeek, GLM, or a custom server. Google Gemini SHALL be active until another is chosen, and the choice SHALL persist.

#### Scenario: Default
- **WHEN** the app is launched for the first time
- **THEN** Google Gemini is the active provider

#### Scenario: Change and persist
- **WHEN** the user chooses Mistral and restarts the app
- **THEN** Mistral is still the active provider

#### Scenario: Upgrade from a Gemini-only version
- **WHEN** a user with a saved Gemini key and chosen model updates the app
- **THEN** Gemini is active with that key and model

### Requirement: Settings per provider
The system SHALL keep the API key and the chosen model separately for each provider, and SHALL never send one provider's key to another.

#### Scenario: Switch back
- **WHEN** the user switches from Gemini to OpenAI and back
- **THEN** the Gemini key and model are used again without re-entry

#### Scenario: Remove one key
- **WHEN** the user removes the OpenAI key
- **THEN** the keys of other providers are kept

### Requirement: Active provider serves all requests
The system SHALL send every new request to the active provider and its chosen model, and SHALL never pair one provider with another's model.

#### Scenario: Unfinished word
- **WHEN** the user switches provider while a word is unfinished
- **THEN** its remaining steps use the new provider and finished steps are kept

#### Scenario: Saved words
- **WHEN** the user switches provider
- **THEN** finished words stay unchanged

### Requirement: AI setup state
AI SHALL count as set up only when the active provider has a chosen model, a key if it requires one, and an address if it is a custom server.

#### Scenario: Key but no model
- **WHEN** an OpenAI key is saved and no model is chosen
- **THEN** no request is sent and the user is directed to settings

#### Scenario: Custom server without a key
- **WHEN** a custom server has an address and a model but no key
- **THEN** requests are sent without a key

### Requirement: Custom server
The system SHALL let the user connect an OpenAI-compatible server by its address, with an optional key, and SHALL check that the server answers before saving the address.

#### Scenario: Reachable server
- **WHEN** the user saves the address of a server that answers
- **THEN** the address is saved and its models can be chosen

#### Scenario: Unreachable server
- **WHEN** the server does not answer
- **THEN** the address is not saved and the user is told the server cannot be reached

#### Scenario: Address changed
- **WHEN** the user saves a different address
- **THEN** the key and model saved for the previous address are removed

### Requirement: Custom server transport
The system SHALL accept an unencrypted address only for a host on the device or its local network.

#### Scenario: Local server
- **WHEN** the user enters `http://192.168.1.20:11434/v1`
- **THEN** the address is accepted

#### Scenario: Public server without encryption
- **WHEN** the user enters an `http` address of a public host
- **THEN** it is rejected and no key is sent

### Requirement: Manual model id
The system SHALL let the user type a model id for any provider.

#### Scenario: List unavailable
- **WHEN** the model list cannot be loaded
- **THEN** the user can type a model id and use it

### Requirement: Uniform results
The system SHALL apply the same validation, retry and failure rules to responses of every provider, including one that cannot enforce a response format.

#### Scenario: Model without a response format
- **WHEN** the chosen model supports only free JSON answers
- **THEN** a valid entry is saved and an invalid one is retried once and then reported

### Requirement: Provider-neutral messages
The system SHALL refer to "AI" or "the AI provider" in messages outside the provider's own settings.

#### Scenario: Server error
- **WHEN** a request fails with a server error while any provider is active
- **THEN** the message says the AI provider is having problems, without naming it
