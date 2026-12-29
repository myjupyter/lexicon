# Proposal

## Why

The word list, search, category and add-word windows were redesigned, but the word card and the conjugation screen still use the old layout. New mobile and desktop mockups (`words-redesign.zip`, screens of the word card and conjugation, light and dark) define their look.

## What Changes

- Word card and conjugation: a centred 760 px column in wide windows.
- Card header: an icon button "tag with plus" instead of the "Categories" chip, outlined category chips.
- Card: the headword appears in the app bar once it scrolls out of view.
- Card content restyled: part-of-speech tabs, transcription, Conjugation button, Translations/Details switch, sense cards, grammar block, forms.
- "From your texts": flat cards, rounded highlight, and the translation styled like example translations.
- Menu and dialogs: restyled; the delete dialog gets a destructive button and the text "The word will be removed with all its meanings."
- Conjugation: equal-width tabs, filled aspect chips, rounded table with horizontal dividers only.

Kept although not in the mockups: "I forgot this word", "Entered as …", variant choice, processing state with Retry, "Also spelled this way", gender next to the transcription, the single part of speech without tabs.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `word-library`: card layout, category controls, headword in the app bar, delete dialog and menu.
- `context-capture`: how texts and their translation look on the card.
- `verb-conjugation`: conjugation screen layout.

## Impact

`lib/ui/word_details/widgets/`, `lib/ui/conjugation/widgets/`, `lib/ui/core/` (shared column, theme) and their widget tests. No data, repository, bloc or Gemini request changes. No new dependencies.

## Out of scope

The category window, the word list, add-word windows, practice screens, and any change to what data a word holds.
