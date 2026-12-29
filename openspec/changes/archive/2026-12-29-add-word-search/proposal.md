# Proposal

## Why

The word list can only be narrowed by category, so finding a saved word means scrolling. Learners often remember a meaning but not the word. The always-visible filter chip also takes space when no filter is set.

## What Changes

- Search the word list by the word (lemma and entered form) and by its translations.
- Search ignores letter case and diacritics (`ecole` finds `école`, `еж` finds `ёж`).
- The app bar gets a search icon and a filter icon.
- The search field is shown only while it is in use or holds text.
- The category chips row is shown only while a filter is set; the `All words` / `Filter` chip is removed.
- Search and category filter work together.
- Adding a word resets both, so the new word is visible.

## Capabilities

### New Capabilities

- `word-search`: finding saved words of the active language by text, and how the search control behaves.

### Modified Capabilities

- `word-categories`: the filter is opened from an app bar icon, and the row above the list appears only when categories are chosen.

## Impact

- Database: new search column on words, schema 10 to 11, backfill of saved words.
- `WordRepository` (queries, counts) and the test fakes.
- `WordsBloc` and the words screen.
- Widget tests that rely on the `All words` chip.
- No new dependencies.

## Out of Scope

- Searching meanings, examples, grammar notes, word forms or source texts.
- Fuzzy matching, typo tolerance, ranking by relevance, match highlighting.
- Search history.
- Changes to duplicate detection or category search.
