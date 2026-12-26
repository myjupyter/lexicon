# Tasks

## 1. Data

- [x] 1.1 Add both tables and the version 4 migration; verify a test that a version 3 database keeps its words and runs
- [x] 1.2 Add the `Category` model and `CategoryRepository` (create, edit, delete, assign, watch); verify tests for Cyrillic duplicate names and both cascades
- [x] 1.3 Run `flutter analyze` and `flutter test`, then commit

## 2. Managing categories

- [x] 2.1 Add the category bloc and screen with name and emoji fields; verify widget tests for create, taken name and edit
- [x] 2.2 Add deletion with a confirmation showing the word count; verify widget tests for confirm and cancel
- [x] 2.3 Run `flutter analyze` and `flutter test`, then commit

## 3. Assigning

- [x] 3.1 Show category chips on the word card with an assignment sheet that can also create; verify widget tests for add, remove, create and an unfinished word
- [x] 3.2 Run `flutter analyze` and `flutter test`, then commit

## 4. Filtering

- [x] 4.1 Add the filter button, sheet with counts and filtering in `WordsBloc`; verify tests for filtering, empty category and deleted filter
- [x] 4.2 Reset the filter when a word is added; verify with a widget test
- [x] 4.3 Run `flutter analyze` and `flutter test`, then commit

## 5. Feedback

- [x] 5.1 Label the icon field "Emoji Icon (optional)"
- [x] 5.2 Add an "Add" action to the filter sheet header; verify a widget test with no words
- [x] 5.3 Add category search to both sheets and the category screen; verify widget tests
- [x] 5.4 Run `flutter analyze` and `flutter test`, then commit
- [x] 5.5 Open category search from a magnifier button; verify widget tests
- [x] 5.6 Filter by several categories; verify a widget test
- [x] 5.7 Show chosen categories in a scrolling row; verify a widget test
- [x] 5.8 Put the categories button first on the word card with a red icon
- [x] 5.9 Load the word list in pages by cursor, filtering in the query; verify repository, bloc and widget tests
- [x] 5.10 Align the filter row to the left; verify a widget test
- [x] 5.11 Keep the word card's categories in one scrolling row; verify a widget test
