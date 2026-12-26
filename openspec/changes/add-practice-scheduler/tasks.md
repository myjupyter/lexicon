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
- [ ] 3.2 Add the schedule editor (weekdays, portion size, control check) with its bloc; verify with widget and bloc tests that values persist per language
- [ ] 3.3 Add "Forgot" with confirmation to word details; verify with a widget test that the word becomes due with 0 points

## 4. Cards

- [ ] 4.1 Implement question selection and answer checking, including French articles and diacritics; verify with unit tests
- [ ] 4.2 Implement hints and option selection; verify with unit tests for short words, shared first letters and fewer than four words
- [ ] 4.3 Build the card session bloc with saving, second look and summary; verify with bloc tests
- [ ] 4.4 Build the card screen and connect the start actions; verify with widget tests for typing, hint, choice and reveal

## 5. Reminders

- [ ] 5.1 Add notification dependencies and Android, iOS and macOS configuration from current plugin documentation; verify each platform builds
- [ ] 5.2 Implement `ReminderService` with rescheduling on schedule and language changes and tap navigation; verify with tests against a fake notification gateway
- [ ] 5.3 Add the reminder switch and time to the schedule editor with permission handling; verify with widget tests for granted and refused

## 6. Integration

- [ ] 6.1 On a device, upgrade an existing install, run a session offline, and receive and tap a reminder with the app closed
