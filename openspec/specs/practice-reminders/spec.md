# practice-reminders Specification

## Purpose

Reminds the user to practise on the days and at the time they chose, without the app running.

## Requirements

### Requirement: Common practice reminder
The system SHALL have one practice reminder for the whole app, not per exercise or language, set from the practice screen. It SHALL be off by default and offer 1 to 4 notifications a day, once by default. They SHALL appear on the chosen reminder days, whether or not anything was practised, even when the app is closed, and tapping one SHALL open the practice screen of the active language.

#### Scenario: Chosen days
- **WHEN** the reminder is on for Monday and Friday at 19:00, once a day
- **THEN** one notification appears on those days only

#### Scenario: Two languages, two exercises
- **WHEN** the reminder is set to 19:00 once a day and the user studies two languages
- **THEN** one notification appears at 19:00

#### Scenario: Switched off
- **WHEN** the user switches the reminder off
- **THEN** no further notification appears

#### Scenario: Not in exercise settings
- **WHEN** the user opens the settings of an exercise
- **THEN** it has no reminder settings

### Requirement: Reminder times
One reminder a day SHALL have a single time. Several SHALL be spread evenly between a chosen start and end time, including both. The reminder settings SHALL show the resulting times.

#### Scenario: Several a day
- **WHEN** the user chooses 3 reminders from 10:00 to 20:00
- **THEN** notifications appear at 10:00, 15:00 and 20:00

### Requirement: Notification permission
The system SHALL ask for notification permission when a reminder is first switched on. When it is refused, the reminder SHALL stay off and the user SHALL be told how to allow it. Practice SHALL work without it.

#### Scenario: Refused
- **WHEN** the user refuses the permission
- **THEN** the switch stays off with an explanation

### Requirement: Reminder days
The user SHALL be able to choose the weekdays of the reminder, every day by default, whatever exercises they practise.

#### Scenario: No weekends
- **WHEN** the reminder days are Monday to Friday
- **THEN** no notification appears on Saturday or Sunday

#### Scenario: Practice on a silent day
- **WHEN** the user opens practice on a day without a reminder
- **THEN** the portions can be started as usual

### Requirement: Earlier reminders are kept
When reminders were on in at least one schedule of a visible language before this change, the common reminder SHALL start on, with the number and times of the one that started earliest in the day and the days of all of them. Otherwise it SHALL start off.

#### Scenario: Two earlier reminders
- **WHEN** English reminded on Monday at 09:00 and French on Friday at 20:00
- **THEN** the common reminder is on for Monday and Friday at 09:00
