# Tasks

Each task is at most 2 hours and ends with its own commit and a short message. `flutter analyze` and `flutter test` must pass before every commit. A task that changes behaviour updates the tests that describe the old one. No code comments.

## 1. Foundations

- [x] 1.1 Add the 600 px width helper in `ui/core`, and `outline`, `error`, `onError` from `theme.json` to both colour schemes; verify with a unit test at 599/600 and a look at settings and add-word fields in both themes
- [x] 1.2 Add `emoji_picker_flutter` 5.0.1 and the light and dark empty-state PNGs with resolution variants; verify `flutter pub get`, a macOS build and an Android build

## 2. Word list

- [x] 2.1 Restyle `WordTile` as a card keeping its content, and lay cards out in lazy rows of N columns; verify widget tests for 1 column at 390, 4 at 1280, and paging
- [x] 2.2 Make the add button circular; verify the add button tests and a check of its shape
- [x] 2.3 Add the three empty states with the illustration and "Show all words"; verify widget tests for each, both themes and a short window (spec `word-library`)

## 3. Chips

- [x] 3.1 Replace the filter bar with "All" plus all categories that toggle the filter, scrollable by mouse drag; verify widget tests for the "Category chips" scenarios

## 4. Search

- [x] 4.1 Move search into the app bar: replacing header with back and clear when narrow, permanent field when wide; verify widget tests for the "Search control in the app bar" scenarios
- [x] 4.2 Add match ranges to `utils/search_key.dart`; verify unit tests for case, diacritics, `ё`, `œ`, `й` and repeated matches
- [x] 4.3 Highlight headword and preview and show the new nothing-found message; verify widget tests in both themes

## 5. Category window

- [x] 5.1 Build the window shell (sheet or dialog by width, header, search, list with counts, "No categories found" and "+ Create", "No categories yet"); verify widget tests at 599 and 600
- [x] 5.2 Add filter mode with a draft in a bloc, "All words", "New category", "Show words" and discard on close, and open it from the header icon; verify bloc tests and the "Filter the word list" scenarios
- [x] 5.3 Add assign mode with "Done" and use it from the word card; verify `word_categories_test.dart` against the new window
- [x] 5.4 Add edit mode with counts, edit, delete and the new confirmation, then remove `CategoriesScreen` and the old sheets; verify the "Delete a category" scenarios and that no old widget is referenced

## 6. Emoji

- [x] 6.1 Add the emoji catalogue interface, its service (merge RU and EN, deduplicate, filter unsupported) and a fake in `testing/`; verify unit tests for search by "чемодан" and "luggage"
- [x] 6.2 Add the suggestion use case with the RU/EN topic table; verify unit tests for "travel", "путешествия" and an unmatched name
- [x] 6.3 Keep suggestions, choice and the manual flag in `CategoryFormBloc`; verify bloc tests for the "Manual choice is kept" scenarios
- [x] 6.4 Redesign the category form with counter and emoji tiles; verify widget tests for create, edit and an icon saved before this change
- [x] 6.5 Build the "Choose emoji" window with a lazy grid and search; verify widget tests for pick, search, "No emoji" and "Cancel"

## 7. Integration

- [x] 7.1 Run the app on macOS and a phone or emulator and compare every screen of `words-redesign.zip` in both themes; verify by listing any differences left and why

## 8. Header and tags

- [x] 8.1 Add the language switcher to the word list header (sheet or menu by width, word counts); verify widget tests at both widths
- [x] 8.2 Replace the filter icon with the pinned "Categories" button and its count; verify widget tests
- [x] 8.3 Add "Any tag" / "Every tag" with the empty intersection state; verify widget tests
