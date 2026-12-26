# Spec Delta

## Purpose

Reminds the user to practise on the days and at the time they chose, without the app running.

## ADDED Requirements

### Requirement: Reminder per schedule
The schedule SHALL let the user switch a reminder on with a time, off by default. A notification SHALL then appear at that time on each practice weekday, even when the app is closed, and tapping it SHALL open the practice screen.

#### Scenario: Chosen days
- **WHEN** reminders are on for Monday and Friday at 19:00
- **THEN** a notification appears on those days only

#### Scenario: Switched off
- **WHEN** the user switches the reminder off
- **THEN** no further notification appears

### Requirement: Notification permission
The system SHALL ask for notification permission when a reminder is first switched on. When it is refused, the reminder SHALL stay off and the user SHALL be told how to allow it. Practice SHALL work without it.

#### Scenario: Refused
- **WHEN** the user refuses the permission
- **THEN** the switch stays off with an explanation

### Requirement: Hidden languages
The system SHALL NOT send reminders for a hidden studied language, and SHALL restore them when the language is added back.

#### Scenario: Hide French
- **WHEN** French is hidden
- **THEN** its reminders stop and its schedule is kept
