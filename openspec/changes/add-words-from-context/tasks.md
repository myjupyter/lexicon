# Tasks

Every task ends with `flutter analyze` and `flutter test` clean and a short commit.

## 1. Storage

- [x] 1.1 Add `contexts` and `word_contexts` tables with a non-destructive 7 to 8 migration; verify with a test that words and categories of a version 7 database survive
- [x] 1.2 Add context models and repository (save, watch by word, move links, delete orphans); verify with repository tests including word deletion

## 2. Text and translation

- [x] 2.1 Add tokenization; verify with unit tests for English and French (elision, hyphens, line breaks, "gave ... up" ranges)
- [x] 2.2 Add translation prompt, parser and direct request; verify with tests for an empty translation, same native language and model errors
- [x] 2.3 Add the queued `context` translate pipeline and register it; verify with worker tests for offline save and resume

## 3. Words from a text

- [x] 3.1 Add saving of a selection to `WordQueue` (new and already saved words, translation fallback); verify with word queue tests
- [ ] 3.2 Pass the text to the word check and apply `usedInText`; verify with prompt, parser and handler tests for one, several and no flagged variants
- [ ] 3.3 Move links on every duplicate and split path; verify with a test per path (add, check, choose, accept suggestion)
- [ ] 3.4 Add the `match` step and append it on every path listed in design.md; verify with handler and queue tests including no matching sense

## 4. UI

- [ ] 4.1 Build the text screen bloc and input with the 2000 character limit and translation states; verify with bloc and widget tests
- [ ] 4.2 Add word selection, expression mode, chips and saving, including the missing-key dialog; verify with widget tests
- [ ] 4.3 Add the long-press target on the add button and "From text" in the add-word sheet; verify with widget tests for release on and off the target
- [ ] 4.4 Show texts with highlights and the matched sense mark on the word card; verify with widget tests for one, several and no texts

## 5. Integration

- [ ] 5.1 On a device with a real key, update over an existing database, add words from an English and a French text, and repeat offline; verify saved words remain, translations arrive and senses are marked
