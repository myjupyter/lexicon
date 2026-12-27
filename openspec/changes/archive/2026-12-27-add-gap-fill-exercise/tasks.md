# Tasks

Every group ends with `flutter analyze` and `flutter test` clean and a commit.

## 1. Shared practice code

- [x] 1.1 Move answer checking and sense selection out of the card folder and make the session summary view independent of the card bloc; verify existing practice tests pass unchanged
- [x] 1.2 Commit: `refactor: share practice parts between exercises`

## 2. Task generation

- [x] 2.1 Add the gap task model, prompt, response schema and parser with the usability checks; verify unit tests cover each rejected case, the B1 default and the chosen sense
- [x] 2.2 Add the `prepare_gaps` pipeline with its retry policy and batches of 10 words; verify tests with a fake model cover 25 words, partial and fully unusable responses
- [x] 2.3 Add the preparation use case with its worker, run deletion and exclusion from the main worker; verify tests for success, offline, missing key, leaving midway and leftover runs
- [x] 2.4 Commit: `feat: generate fill-the-gap tasks`

## 3. Answers and scoring

- [x] 3.1 Add `ExerciseType.gaps`, `GapCheckHandler` and its review pipeline; verify tests cover each score in the spec, French leniency and a deleted word
- [x] 3.2 Commit: `feat: score fill-the-gap answers`

## 4. Session UI

- [x] 4.1 Add the gap session bloc with preparation, failure, card and summary states; verify bloc tests for each scenario of `practice-gap-fill`, including wrong form and second look
- [x] 4.2 Commit: `feat: add fill-the-gap session logic`
- [x] 4.3 Add the Material 3 preparation and card screens and list the exercise on the practice screen; verify widget tests for the word list, "Start", "Retry" and the help buttons
- [x] 4.4 Commit: `feat: add fill-the-gap screens`

## 5. Common reminder and no practice days

- [x] 5.1 Add the `PracticeReminder` model, its storage and the carry-over from saved schedules; verify repository tests for no earlier reminder, one, two and a hidden language, including the carried days
- [x] 5.2 Schedule notifications from the common reminder and its weekdays; verify tests for chosen days, several times, no days and tap handling
- [x] 5.3 Commit: `refactor: one practice reminder for the app`
- [x] 5.4 Move the reminder settings to the practice screen, with the permission request; verify widget tests for switching on, choosing days, refusal and several times
- [x] 5.5 Commit: `feat: set the reminder on the practice screen`
- [x] 5.6 Remove practice days from the model, portion composition, practice screen and schedule screen, leaving exercise settings; verify tests that a portion starts on any weekday and the settings show only size and control check
- [x] 5.7 Commit: `refactor: remove practice days of exercises`

- [x] 5.8 Make the control check one setting set from the practice screen, carrying over earlier ones; verify repository tests for the carry-over and a widget test for switching it on

## 6. Integration

- [x] 6.1 Run a session with a real key in English and in French at A2 and C1; verify sentences match the level and have one fitting answer, and that Cards still works offline
