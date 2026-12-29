# Tasks

Each task is at most 2 hours. After each one run `flutter analyze` and `flutter test`, then commit with the message given.

## 1. Window

- [x] 1.1 Add the shared frame (sheet or dialog by width, header, scrollable middle, fixed bottom, pull-to-close moved to `ui/core/`); verify with widget tests at 400px and 1200px and the existing category window tests. Commit: `Add the add-word window frame`
- [x] 1.2 Make "From text" a step of the window, remove `FromTextScreen.route` and `onFromText`, and open the text step on long press; verify navigation and back with updated `add_flow_test.dart`. Commit: `Move From text into the add window`
- [x] 1.3 Restyle the word and text steps to the mocks; verify against mobile 23-26, 30 and desktop 12-15, 19 in both themes. Commit: `Restyle the input steps`

## 2. Selection

- [x] 2.1 Replace expression mode with `items` and `open` in `FromTextBloc`, including "Done", clearing and saving items only; verify with bloc tests for each `context-capture` selection scenario. Commit: `Collect taps into a new expression`
- [x] 2.2 Build the bottom panel ("Nothing selected yet", "New expression", one row of chips, "Save words · N", errors); verify with widget tests and mobile 27-29. Commit: `Add the selection panel`
- [ ] 2.3 Draw word pills with both colors and kept line breaks; verify against mobile 31-32 and desktop 20-21 in both themes and scroll a 2000-character text. Commit: `Highlight selected words as pills`

## 3. Drafts

- [ ] 3.1 Add `DraftRepository` and wire it in `config/`; verify with unit tests for save, load, clear, per-language separation and a damaged entry. Commit: `Add the draft repository`
- [ ] 3.2 Restore and clear the typed word in `AddWordBloc`; verify with bloc tests for reopen, success and failure. Commit: `Keep the typed word as a draft`
- [ ] 3.3 Restore and clear text, selection, translation and step in `FromTextBloc`, resetting the selection when the text changes; verify with bloc tests for each draft scenario. Commit: `Keep the text selection as a draft`
- [ ] 3.4 Add the clear button to the "Text" field; verify with a widget test that the text and draft are cleared and the button hides. Commit: `Add a clear button to the text field`

## 4. Integration

- [ ] 4.1 Run the app on a phone and on macOS and walk through both specs, including the keyboard, swipe down, resizing and restart; verify no failing step remains. Commit any fixes: `Polish the add window`
