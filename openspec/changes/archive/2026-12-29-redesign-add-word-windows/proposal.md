# Proposal

## Why

"Add word" and "From text" do not match the new design: they are two separate windows, expressions need a special mode, and whatever was typed is lost when the window closes.

## What Changes

- "From text" becomes a step of the add-word window instead of a separate screen or dialog.
- The window is a bottom sheet in narrow windows and a 560px dialog as tall as its content in wide ones.
- Tapped words collect in "New expression"; "Done" turns them into a chip. **BREAKING**: a tap no longer creates an item at once, and "Select expression" is removed.
- "Save words · N" counts the chips. An unfinished expression is not saved.
- The typed word, the text and the selection are kept as a draft per language and survive an app restart.
- The "Text" field gets a clear button.
- "Back" returns from word selection to the text.

Out of scope: the word list, search, categories and language switcher; how words are analysed and stored; syncing drafts between devices.

## Capabilities

### New Capabilities

- `add-word-window`: the window for adding words, its steps, controls and drafts.

### Modified Capabilities

- `context-capture`: entry into "From text", word selection and what is kept when the window closes.

## Impact

- `lib/ui/add_word/`, `lib/ui/from_text/`, `lib/ui/words/widgets/words_screen.dart`, `lib/ui/core/`.
- A new draft repository over `SharedPreferences`; no database migration.
- Tests under `test/ui/add_word/` and `test/ui/from_text/`.
