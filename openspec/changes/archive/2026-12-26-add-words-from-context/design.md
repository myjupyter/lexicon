# Design

## Context

See proposal.md - Why. Words are enriched by a persistent pipeline (`PipelineRuns`/`PipelineSteps`) that already accepts any subject type. `AppDatabase` drops and recreates every table on upgrade. Model access is one call, `LanguageModel.generateJson`.

## Goals / Non-Goals

**Goals:** reuse the queue and card for words from texts; keep the whole text so a later text library needs no data change.

**Non-Goals:** text library UI, platform share integrations, sentence splitting, rich tokenization (lemmas, punctuation-aware NLP) on the device.

## Decisions

### The text is kept whole
One request translates the whole text, and the card shows the whole text. Users are expected to paste one to three related sentences.
Alternative: split into sentences and show only the relevant one - more code and validation for little gain at this size.

### Storage
- `contexts`: id, studiedLang, nativeLang, text, translation?, createdAt.
- `word_contexts`: id, wordId (cascade), contextId (cascade), rangesJson (character ranges in the text; one link per word and context), groupIndex?, senseIndex?, matched.

Deleting a word also deletes contexts left without links, in the same transaction.
Alternative: copy the text into the word's JSON - duplicates the translation and loses the text.

### Translation is direct, with a queued fallback
The text screen calls the model directly. If saving happens without a translation (offline, no key, error, still running), a run with subject type `context` and one `translate` step is queued in the language's lane, before the word runs, and uses the existing retry and pause rules.
Alternative: always queue it - the user would wait behind earlier words for the thing on screen.

### The word check gets the text
For a word with a link, the check message carries the word and its newest text, and each variant is flagged `usedInText`. Exactly one flagged variant is treated as chosen; the others stay as addable variants. Otherwise the existing `choose` step applies. The flag is absent from requests for typed words.
Alternative: report only the used variant - "Add variant later" would lose its options.

### Senses are matched by a separate step
A `match` step (argument: link id) sends the text, the selected words and the numbered senses of the word's groups and receives a group and sense index, or none. It is appended after the `group` steps and before `details`: by the check, by choosing, by adding a variant, and when a text is attached to a saved word (which requeues a finished run).
Alternative: ask for the sense inside the `group` request - works only for new words.

### Links move with duplicates
Every path that discards a new word in favour of a saved one (`add`, check, choose, accept suggestion) re-points its links first. On a split into several cards, the link stays with the card of the flagged variant, else the first.

### Selection UI
Tokens are runs of letters and digits with inner apostrophes and hyphens. A tap toggles a single-word item. An "Expression" toggle collects the following taps into one item. Selected items are listed as removable chips. The item text is its tokens in order, joined by spaces.
Alternative: long-press to join - not discoverable.

### Add button gesture
A widget wraps the FAB, shows the "From text" target in an overlay on long press and hit-tests the release position. The FAB tooltip is replaced by a semantic label, because the tooltip claims the long press.

## Risks / Trade-offs

- A finished word shows as waiting while its `match` step runs, and as failed if it fails → the card content stays visible; Retry works.
- One extra request per word from a text → the request is small and uses the existing rate-limit policy.
- A text near the 2000 character limit makes a long card section and a bigger check request → accepted; typical texts are a few sentences.
- A long press is easy to miss → the sheet offers the same entry.
- A faulty migration loses user data → migration test from a version 7 database.

## Migration Plan

Schema 8. From version 7 only create the two tables; older versions keep the current recreate path. No rollback: an older app cannot open a version 8 database.
