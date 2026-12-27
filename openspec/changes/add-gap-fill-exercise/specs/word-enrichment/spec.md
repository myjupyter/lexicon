# Spec Delta

## MODIFIED Requirements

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
