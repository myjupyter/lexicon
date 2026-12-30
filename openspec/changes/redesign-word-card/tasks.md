# Tasks

Each task is at most 2 hours and ends with its own commit and a short message. `flutter analyze` and `flutter test` must pass before every commit. A task that changes behaviour updates the tests that describe the old one. No code comments.

## 1. Foundations

- [x] 1.1 Add the centred 760 px column in `ui/core`, use it on the card and all conjugation states; verify widget tests at 1280 and 390, including scrolling over a margin
- [x] 1.2 Set the tab indicator to `primary` and add the shared translation style, used by `ExampleText`; verify a look at both themes

## 2. Word card

- [x] 2.1 Show the headword in a tinted app bar once scrolled out of view; verify a widget test for the "Headword while scrolled" scenario
- [x] 2.2 Replace the "Categories" chip with the tag-and-plus button (tooltip "Categories") and outlined chips; verify `word_categories_test.dart`
- [x] 2.3 Restyle part-of-speech tabs, transcription with gender, Conjugation button and Translations/Details switch; verify `word_details_test.dart`
- [x] 2.4 Restyle sense cards, grammar block and "Met in your text"; verify expand and collapse tests and both themes
- [x] 2.5 Restyle the forms table and form cards; verify `details_block_test.dart`
- [x] 2.6 Restyle the "From your texts" cards and put the translation in the shared style; verify `word_texts_test.dart` with and without a translation
- [x] 2.7 Paint the rounded highlight; verify widget tests for a wrapping multi-word span and a large text scale
- [x] 2.8 Restyle processing state, variant choice and "Also spelled this way"; verify their existing tests

## 3. Menu and dialogs

- [x] 3.1 Restyle the menu, the "Forgot" dialog and the delete dialog with its new text and destructive button; verify the delete and forget tests

## 4. Conjugation

- [x] 4.1 Restyle tabs, aspect chips and table; verify `conjugation_test.dart`
- [x] 4.2 Check French conjugations (avoir, être, either auxiliary, pronominal) at 390 px; verify a widget test without horizontal overflow

## 5. Integration

- [x] 5.1 Run the app on macOS and a phone and compare with mobile mockups 33-40 and desktop mockups 22-29 in both themes; fix differences
