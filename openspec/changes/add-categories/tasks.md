# Tasks

## 1. Data

- [x] 1.1 Add both tables and the version 4 migration; verify a test that a version 3 database keeps its words and runs
- [x] 1.2 Add the `Category` model and `CategoryRepository` (create, edit, delete, assign, watch); verify tests for Cyrillic duplicate names and both cascades
- [x] 1.3 Run `flutter analyze` and `flutter test`, then commit

## 2. Managing categories

- [ ] 2.1 Add the category bloc and screen with name and emoji fields; verify widget tests for create, taken name and edit
- [ ] 2.2 Add deletion with a confirmation showing the word count; verify widget tests for confirm and cancel
- [ ] 2.3 Run `flutter analyze` and `flutter test`, then commit

## 3. Assigning

- [ ] 3.1 Show category chips on the word card with an assignment sheet that can also create; verify widget tests for add, remove, create and an unfinished word
- [ ] 3.2 Run `flutter analyze` and `flutter test`, then commit

## 4. Filtering

- [ ] 4.1 Add the filter button, sheet with counts and filtering in `WordsBloc`; verify tests for filtering, empty category and deleted filter
- [ ] 4.2 Reset the filter when a word is added; verify with a widget test
- [ ] 4.3 Run `flutter analyze` and `flutter test`, then commit
