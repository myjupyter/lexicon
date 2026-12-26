# Proposal

## Why

Lexicon saves words but offers no way to memorise them. The user needs practice that comes back at growing intervals, at a pace they choose, and that new exercise types can later plug into.

## What Changes

- A scheduler that keeps, per word and exercise type, the progress and the next day to practise, and builds a portion of words from it.
- A schedule per exercise type and studied language: days, reminder times, words per portion, and an optional control check of learned words.
- Local reminder notifications at the chosen days and time.
- A first exercise, cards: type the word, with up to three letter hints, a choice of up to eight words, or the answer shown. Full answers score 1, helped answers 0.5, shown answers 0.
- Practice outside the schedule: another portion, or a repeat of words already practised.
- A "Forgot" action on the word card that restarts the word from zero.
- A history of every answer, stored apart from the words, for later statistics.
- A "Practice" item in the drawer, separate from Settings.

## Capabilities

### New Capabilities

- `practice-scheduling`: progress, intervals, learned words, portions, schedules, practice outside the schedule, answer history.
- `practice-cards`: the card exercise, its help steps and scoring.
- `practice-reminders`: notifications for scheduled practice.

### Modified Capabilities

None. Existing requirements keep their behaviour.

## Impact

- Database schema 8 to 9 with three new tables; the upgrade step must be fixed to run per version.
- New dependencies for local notifications and time zones; notification permission and manifest entries on Android, iOS and macOS.
- New code under `lib/domain/use_cases/practice`, `lib/data` and `lib/ui/practice`; small changes to the drawer and word details.

## Out of Scope

- Other exercise types, including phrase translation graded by a model.
- Statistics screens (only the history is stored).
- Sync with Google Drive.
- Gap-fill questions from saved texts.
- Generating wrong options with a model.
- Adaptive algorithms such as FSRS.
