# Proposal

## Why

Cards train recall of a word from its translation, but do not show how the word is used. A fill-the-gap exercise makes the user learn and recall a word from the context of a sentence that matches their language level.

## What Changes

- A second exercise type, "Fill the gaps", with its own progress and portions on the existing scheduler.
- Before a session, sentences for the words of the portion are generated with Gemini. Meanwhile a preparation screen lists the words that will be tested.
- A card shows a sentence with one gap. The user types the word, looks at its translation, picks one of the model's options, or reveals the answer.
- Sentences match the user's level of the studied language, B1 when none is set.
- Sentences are kept only for the session. Nothing about them is stored or synced.
- **BREAKING** Exercises no longer have practice days. Portion size stays a setting of each exercise.
- The control check of learned words becomes one setting for the whole app, set from the practice screen.
- **BREAKING** Reminders move out of exercise schedules into one reminder for the whole app, set from the practice screen, with its own weekdays.

## Capabilities

### New Capabilities

- `practice-gap-fill`: preparation of sentences, the gap card, its help steps and scoring.

### Modified Capabilities

- `practice-scheduling`: practice days are removed; a portion is available every day; the control check is one common setting.
- `practice-reminders`: one common reminder replaces the reminders per schedule.
- `word-enrichment`: the preparation of an exercise is requested outside the word queue.

## Impact

- No database schema change and no new dependencies.
- The schedule screen becomes an exercise settings sheet with the portion size; saved reminders are carried over.
- A new pipeline with its own worker; the main worker must exclude it.
- New code under `lib/domain/use_cases/practice/gaps` and `lib/ui/practice`; answer checking and the session summary become shared by both exercises.
- Uses the user's API key on every session, and the exercise needs a network connection.

## Out of Scope

- Saving or reusing generated sentences, and linking them to words or senses.
- Offline use of this exercise.
- Letter hints and several gaps in one sentence.
- Sentences from the user's saved texts.
- Changing the card exercise.
