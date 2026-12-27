# practice-reminders Specification

## Purpose

Reminds the user to practise on the days and at the time they chose, without the app running.

## Requirements

### Requirement: Reminder per schedule
The schedule SHALL let the user switch reminders on, off by default, and choose how many arrive on a practice day, from 1 to 4, once by default. Notifications SHALL appear at those times on each practice weekday, whether or not the portion is already done, even when the app is closed, and tapping one SHALL open the practice screen.

#### Scenario: Chosen days
- **WHEN** reminders are on for Monday and Friday at 19:00, once a day
- **THEN** one notification appears on those days only

#### Scenario: Switched off
- **WHEN** the user switches the reminder off
- **THEN** no further notification appears

### Requirement: Reminder times
One reminder a day SHALL have a single time. Several SHALL be spread evenly between a chosen start and end time, including both. The schedule SHALL show the resulting times.

#### Scenario: Several a day
- **WHEN** the user chooses 3 reminders from 10:00 to 20:00
- **THEN** notifications appear at 10:00, 15:00 and 20:00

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
