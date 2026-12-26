# Spec Delta

## MODIFIED Requirements

### Requirement: One word at a time
The system SHALL run at most one request at a time and SHALL work through waiting words of the studied languages in the order they were added, finishing the steps of one word before starting the next.

#### Scenario: Several words added
- **WHEN** the user adds "run" and then "record" in quick succession
- **THEN** no request for "record" starts until "run" is finished or has stopped

#### Scenario: Requested by the user
- **WHEN** the user asks for a conjugation while words are waiting
- **THEN** it is requested next, after the request already running
