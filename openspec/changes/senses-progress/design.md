# Design

## Context

Senses live inside `words.groupsJson` and are addressed by position (`groupIndex`, `senseIndex`). Progress is in `word_progress`, keyed by word and exercise. Branch `refactor/senses-table` holds an uncommitted first draft of the senses table and of `senseId` links. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:** senses addressable by a stable id, progress stored with the sense, the same domain shape `Word -> groups -> senses`.

**Non-Goals:** changing how answers are scored.

## Decisions

### Schema

```
words 1--* senses 1--* word_contexts (senseId, nullable)
                  1--* review_events (senseId)

senses: id, wordId, groupId, partOfSpeech, position,
        translationsJson, meaning, grammar, examplesJson,
        isLearning, score, fullStreak, dueDay, lastScoredDay,
        learnedAt, updatedAt
words:  + filledBy (model name, nullable)
```

- Groups (transcription, gender, forms, conjugation) stay in `words.groupsJson` with an id. A groups table would add joins and nothing points to a group from outside the word.
- The `word_progress` columns move over unchanged, without `exerciseType`, so the scoring rules do not change. Deriving `dueDay` from the score was rejected: "I forgot this word" sets it apart from the interval.
- The word score is computed, never stored.
- `filledBy` is written when an enrichment or refill run finishes.
- Writing a word's content never writes the mark or progress columns.
- Sense ids are random: a card moves between devices as a whole.

### Matching senses on rewrite
By id, then by normalised meaning, then by a shared translation, within a group. No model call. An unmatched sense that is marked or practised is kept, together with its group.

### Pipelines

```
enrich    classify -> group(groupId) -> match -> details(groupId) -> mark
refill    refill   -> group          -> match -> details          -> mark
review_*  answer -> check -> score          (senseId in the arguments)
gaps      generate -> ready                 (senseId in each task)
conjugate conjugate(groupId)
```

- `mark` is a local step that marks the default senses when none is marked. A step is visible and retried like the others; doing it in `onDone` would hide it.
- Steps address groups by id, so rewriting groups cannot shift them.
- The sense is chosen when the question is built and travels to `score`, so a mark changed in between cannot redirect the answer.
- Every path that queues enrichment steps (classify, choose, adding a variant, refill) ends with `mark`.

### Choosing the sense of a word
Among marked senses: one already answered today, else the most overdue one being learned, else a never practised one, else a due check. One function decides it for portions, cards and gap preparation.

### Screens
- Source: `words-redesign.zip` (not in git), light and dark, mobile screens 33, 34, 39, 40, 42, 43 and their desktop versions; colours from `theme.json`, ring colours from the screens.
- One ring widget in three sizes; the word ring is 48px, aligned with the right edge of the sense cards.
- The word menu keeps "Refill with AI", "I forgot this word" and "Delete word", although the design shows only the last one.
- The button of the only marked sense stays "Learning" when tapped.

## Risks / Trade-offs

- [Matching by text can miss a reworded sense] -> the old sense is kept, so the card may hold two near duplicates.
- [Marking many senses lowers the word score and fills portions] -> only one sense of a word is asked a day.
- [A ring can show 10 for a sense that is not learned] -> accepted until scoring is revisited.
- [The database is recreated] -> accepted, there is no data to keep.
