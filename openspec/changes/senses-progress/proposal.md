# Proposal

## Why

A word can have several meanings and parts of speech, but progress is kept for the word as a whole and for each exercise separately. The app cannot tell which meaning the user learns or how well they know it.

## What Changes

- Senses move from the word's content into their own table. Each sense has its own learning mark and progress.
- The user chooses which senses of a word to learn. By default it is the sense met in a saved text, otherwise the first one.
- Progress belongs to a sense and is shared by all exercises, on a scale from 0 to 10.
- The score of a word is the average score of its marked senses.
- **BREAKING** `word_progress` is removed and the local database is recreated. No data is carried over.
- The word screen and the word list show scores as rings, senses get a "Learn" button, and the card names its source, following the designs in `words-redesign.zip`.
- Pipelines are reworked to address senses and groups by id and to set the default mark.

## Capabilities

### New Capabilities

- `sense-learning`: which senses of a word are learned, the word score, and keeping both when a card is refilled.

### Modified Capabilities

- `practice-scheduling`: progress per sense instead of per word and exercise, 0 to 10 scale, portions and "Forgot" over marked senses.
- `practice-cards`: the card asks a marked sense.
- `practice-gap-fill`: progress is shared with cards; sentences use a marked sense.
- `word-library`: the card shows whether a model filled it.

## Impact

Database schema, word, context and practice repositories, the enrich, refill, review, gap preparation and conjugation pipelines, the word screen, the word list, and their tests. No new requests to the language model.

## Out of Scope

- The scoring process itself: points, penalties, intervals and the rule for a learned sense keep their current behaviour, only expressed on the new scale.
- Synchronisation.
- The rest of the redesign in `words-redesign.zip`: search, categories, language choice and adding words.
