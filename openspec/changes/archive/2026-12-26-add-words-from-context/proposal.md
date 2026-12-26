# Proposal

## Why

Words are met inside texts, but Lexicon only accepts one word at a time: the sentence is lost, the meaning has to be guessed without it, and a phrase made of unclear words stays untranslated.

## What Changes

- A long press on the add button reveals "From text"; the user slides onto it and releases. The same entry is reachable by tap from the add-word sheet.
- The user pastes a text of up to 2000 characters and sees its translation.
- The user taps the unknown words; words that are not adjacent can be joined into one expression ("gave ... up").
- Saving keeps the text, its translation and the selected words. The words go through the usual queue.
- The text decides which word is meant and which sense is used.
- The word card shows the texts the word was met in, with the word highlighted and the translation.
- Selecting an already saved word adds the text to its card.
- The database upgrade keeps saved words.

## Capabilities

### New Capabilities
- `context-capture`: adding words from a pasted text, keeping that text and showing it on word cards.

### Modified Capabilities
- `word-analysis`: the word check takes the text into account.
- `word-enrichment`: translation of a pasted text is requested while the user waits, outside the queue.
- `word-library`: a saved word selected again in a text gains the text.

## Out of Scope

- Text-selection menu, Share and macOS Services integration.
- A list of saved texts, reopening or editing a text, adding words to it later.
- Reading text from images or links.
- Saving a text from which no word was selected.
- Splitting a text into sentences.
- Sync to Google Drive.

## Impact

- Database: two new tables, schema version 8, first non-destructive migration.
- AI requests: a new translation request, one extra request per word added from a text, the text added to the word check.
- UI: add button, new text screen, add-word sheet, word card.
- No new dependencies.
