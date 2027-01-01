# Tasks

## 1. Storage

- [x] 1.1 Add `senses.confirmations`, bump the schema version to 17 and regenerate the database code
- [x] 1.2 Store the chosen exercises and extra repetitions per language in `PracticeRepository`
- [x] 1.3 Run `flutter analyze` and `flutter test`, commit

## 2. Scoring

- [x] 2.1 Give `ExerciseType` a ceiling and a penalty, add the ceiling of a chosen answer, and apply them in `scoreAnswer`
- [x] 2.2 Count confirmations, decide learned by the goal, and make a failed sense due the next day
- [x] 2.3 Update `scoring_test.dart`, run `flutter analyze` and `flutter test`, commit

## 3. Portions and goal

- [x] 3.1 Filter marked senses by exercise before `askedSense` in `Practice`, for composing and for `senseOf`, keeping senses answered today
- [x] 3.2 Recompute `learnedAt` when the goal changes and count the senses that would return
- [x] 3.3 Test new, passed, fallen back, checked and goal change cases, run `flutter analyze` and `flutter test`, commit

## 4. Attempts

- [x] 4.1 Add `ReviewResult.missed` and the attempt number to `CardInput` and `GapInput`
- [x] 4.2 Decide attempts in both check handlers and move the wrong form check into the gap check
- [x] 4.3 Count attempts in both session blocs and test them
- [x] 4.4 Run `flutter analyze` and `flutter test`, commit

## 5. Screens

- [x] 5.1 Following `docs/design_guide.md`, add the learning goal sheet with the extra repetitions and the returning senses confirmation
- [x] 5.2 Offer only chosen exercises on the practice screen
- [x] 5.3 Fill rings towards the goal and show the check mark when learned
- [x] 5.4 Show the attempts left on both cards and the answer after the third failure
- [x] 5.5 Update the screen tests, run `flutter analyze` and `flutter test`, commit

## 6. Days per exercise

- [x] 6.1 Keep a practice day per exercise and let the score rise once a day
- [x] 6.2 Mark practice-only cards and show when the next words come
