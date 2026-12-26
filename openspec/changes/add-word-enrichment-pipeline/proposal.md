# Proposal

## Why

A word cannot be added without a working connection, key and quota, and the single request limits how much can be explained. The flat list of senses also allows only one transcription per word, which is wrong for words such as "record".

## What Changes

- **BREAKING** A word is saved as soon as it is submitted, also offline or without a key. The add sheet closes at once and no longer waits for the model.
- The entry is filled in the background by a persisted pipeline: one step checks the word and lists its part-of-speech groups, then one step per group writes its senses.
- **BREAKING** An entry is organised by part-of-speech groups, each with its own transcription and senses. Words saved by the current app are deleted on upgrade.
- Each pipeline step has a retry policy per kind of failure: number of attempts and delay strategy (none, fixed, linear, exponential).
- Pipeline state is stored explicitly. Unfinished work resumes on app start, return to the app, restored network, a saved key, or a manual retry.
- A queue processes one word at a time. A failure that affects every word pauses the queue; a failure of one word does not.
- The list and details mark words that are in progress, unfinished, or need the user's decision. The app shows an in-app notice when the queue stops.
- Misspelled and non-word inputs stay in the list until the user accepts a suggestion or deletes them.

## Capabilities

### New Capabilities
- `word-enrichment`: Background, resumable filling of saved words through persisted pipelines: states, ordering, failure handling, and resumption.

### Modified Capabilities
- `word-analysis`: Entry organised by part-of-speech groups; outcomes and errors are reported on the saved word; a missing key no longer blocks adding.
- `word-library`: Words are saved before analysis; list and details show partial entries and their state.
- `app-settings`: Adding a word without a key saves it; unfinished words keep their language.

## Impact

- **Code:** word prompt and response parser, word model, drift tables and repository, add, list and details screens, dependency setup. New pipeline engine.
- **Data:** database schema version 2, destructive upgrade.
- **Dependencies:** `connectivity_plus`.
- **External:** one word now costs one request plus one per group.

## Out of Scope

- Word forms and tense table, guidewords, register labels, collocations (next change).
- Running while the app is closed, and system notifications.
- Regenerating a finished entry (the pipeline must allow adding it later).
- Other AI providers or a custom model.
- Phrasal verbs and idioms listed inside a headword entry.
