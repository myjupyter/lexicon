# Proposal

## Why

One spelling can be several words ("lie" lay or lied, "le tour" or "la tour", "suis" from être or suivre). Today the app silently merges or guesses them. Language rules are also picked by a French-or-else-English ternary, so a new language would silently get English rules.

## What Changes

- Describe each studied language in one profile; adding a language without a profile does not compile.
- The word check returns one or more variants, one per distinct word behind the input. Polysemy of one word is not a variant.
- With several variants, the word waits for the user, who selects one or more on the card.
- Selected variants with the same lemma share one card; different lemmas become separate cards.
- Unselected variants of the card's lemma can be added from the card later.
- French noun variants carry their gender, shown on the card.
- **BREAKING**: the local database is recreated, erasing saved words.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `word-analysis`: detects words spelled alike and French noun gender.
- `word-enrichment`: filling stops for a choice before meanings are requested.
- `word-library`: choosing variants, adding one later, telling their groups apart.

## Impact

`lib/domain/use_cases/enrichment/`, `word_queue.dart`, `WordGroup`, `Word`, the `words` table, word details screen and state texts.

## Out of Scope

- Word forms, grammar attributes, and conjugation (separate changes).
- Merging new variants into a card when an inflected form leads to an already saved lemma.
- Keeping existing data across the upgrade.
- New studied languages.
