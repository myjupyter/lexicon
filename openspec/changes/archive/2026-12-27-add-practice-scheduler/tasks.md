# Tasks

Commit each numbered task with a short message after `flutter analyze` and `flutter test` pass.

## 1. Storage

- [x] 1.1 Add the three practice tables, schema 9 and per-version upgrade steps; verify with migration tests from versions 6, 7 and 8 that existing words and texts survive as specified
- [x] 1.2 Add `PracticeRepository` for progress, events and schedules with defaults; verify with repository tests including cascade delete

## 2. Scheduler

- [x] 2.1 Implement scoring, intervals, learned state and control checks as pure functions; verify with unit tests for each scenario of those requirements
- [x] 2.2 Implement portion composition, today's count, second look and extra and repeat modes; verify with unit tests for backlog, check limit, interrupted portion and cramming

## 3. Practice screen and schedule

- [x] 3.1 Add the "Practice" drawer item, screen and bloc with today's progress and extra practice actions; verify with widget tests per active language
- [x] 3.2 Add the schedule editor (weekdays, portion size, control check) with its bloc; verify with widget and bloc tests that values persist per language
- [x] 3.3 Add "Forgot" with confirmation to word details; verify with a widget test that the word becomes due with 0 points

## 4. Cards

- [x] 4.1 Implement question selection and answer checking, including French articles and diacritics; verify with unit tests
- [x] 4.2 Implement hints and option selection; verify with unit tests for short words, shared first letters and fewer than four words
- [x] 4.3 Build the card session bloc with saving, second look and summary; verify with bloc tests
- [x] 4.4 Build the card screen and connect the start actions; verify with widget tests for typing, hint, choice and reveal

## 5. Reminders

- [x] 5.1 Add notification dependencies and Android, iOS and macOS configuration from current plugin documentation; verify each platform builds
- [x] 5.2 Implement `ReminderService` with rescheduling on schedule and language changes and tap navigation; verify with tests against a fake notification gateway
- [x] 5.3 Add the reminder switch and time to the schedule editor with permission handling; verify with widget tests for granted and refused

## 6. Integration

- [ ] 6.1 On a device, upgrade an existing install, run a session offline, and receive and tap a reminder with the app closed

## 7. Several reminders a day

- [x] 7.1 Add the reminder count and end time with schema 10, and schedule a notification per time; verify with a migration test from version 9, unit tests for the spread times and reminder service tests
- [x] 7.2 Add the count, start and end controls with a summary of the times to the schedule editor; verify with widget tests

## 8. Answers as pipelines

- [x] 8.1 Make each worker take, recover and reset only its own run types; verify with repository and worker tests
- [x] 8.2 Process card answers as manual `answer`, `check` and `score` steps on a practice worker and move the session flow into `PracticeSession`; verify with pipeline, bloc and widget tests

## 9. Session summary

- [x] 9.1 Show the shares of scores as a chart and the words of each score with links to their cards; verify with bloc and widget tests
