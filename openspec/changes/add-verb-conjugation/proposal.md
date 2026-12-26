# Proposal

## Why

French verbs change with person and tense, and learners need the whole paradigm when they study a verb. Fetching it for every verb would slow the queue for tables that are rarely opened.

## What Changes

- A verb group gets a "Conjugation" action that opens all tenses on one screen, as tables in tabs.
- French: on first use, one request fetches the simple tenses; compound tenses are built in the app from the auxiliary and past participle. The result is saved.
- English: all tenses are built in the app from the saved forms, with no request.
- A requested conjugation runs before other waiting work.
- A failed conjugation does not mark the word as failed.
- **BREAKING**: the local database is recreated, erasing saved words.

## Capabilities

### New Capabilities

- `verb-conjugation`: full verb paradigms on demand.

### Modified Capabilities

- `word-enrichment`: a user request can go ahead of waiting words.
- `word-grammar`: English phrasal verbs get details.
- `word-grammar`: conjugable verbs show their attributes instead of a details view.

## Impact

A second pipeline, run priority in the pipeline tables, per-language tense builders, `WordGroup`, a new screen.

## Out of Scope

- Conjugating expressions.
- Passive voice.
- Verbs saved without details (no action is shown).
- Audio pronunciation of conjugated forms.

## Depends On

`add-word-details`.
