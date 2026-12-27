# Design

## Context

No practice feature exists. Data is local in Drift (schema 8), settings in shared preferences. `AppDatabase.onUpgrade` runs `_addContexts` for any upgrade from 7 or later, so a ninth version would try to create existing tables. Layering follows `docs/arch_guide.md`.

## Goals / Non-Goals

**Goals:** a scheduler that knows nothing about cards; scheduling rules testable without database or UI.

**Non-Goals:** background execution; a plugin system for exercises.

## Decisions

**Computed queue, no cron.** A portion is a query at the moment it is needed. A materialised queue was rejected: changing or switching off the control check would require rewriting it.

**Pure scheduler.** `lib/domain/use_cases/practice` holds scoring, intervals and portion composition as pure functions with an injected clock. A new exercise type adds an `ExerciseType` value and its UI.

**Answers run through pipelines.** A shown card is a run on the existing engine: `answer`, then `check`, then `score`. A step is manual (`answer` waits for the user's input), local (`check`, `score`) or, later, a model request, so automating a step means replacing its handler or adding one, such as a model check between `check` and `score`. A rejected typed answer appends another `answer` step to the same run. A second `PipelineWorker` owns the review run types and the other takes everything else, so an answer never waits for a model request made for adding words, and offline pauses there do not reach practice. The score and its write are one step, committed with the step status. Portions stay a query. The session order, second look and summary live in `PracticeSession`, independent of the exercise.

**Tables** (progress is separate from `words`):

| Table | Columns | Key |
|---|---|---|
| `word_progress` | word_id, exercise_type, half_points, full_streak, due_day, last_scored_day, learned_at | (word_id, exercise_type) |
| `review_events` | id, word_id, exercise_type, created_at, result, score_halves, half_points_before, half_points_after, mode (null for "Forgot"), is_check | id |
| `practice_schedules` | exercise_type, studied_lang, weekdays, batch_size, reminder_enabled, reminder_minutes (start), reminder_to_minutes, reminder_count, check_learned_days (null = off) | (exercise_type, studied_lang) |

Both word tables reference `words` with cascade delete.

- Points are integer half-points (0 to 10), avoiding floating point comparisons.
- Days are local calendar dates, so an evening answer is due the next morning.
- A word without a progress row is new; nothing is backfilled.
- Check due dates are derived from `last_scored_day` and the schedule, not stored.
- The portion count for today is the number of distinct words with a `portion` event today.
- `is_check` marks answers to learned words, so the check limit holds when a portion is resumed.
- `review_events` is append-only with UUID ids, so a later sync can merge it. Deriving progress from events only was rejected: every queue query would replay history.

**Fixed ladder over FSRS.** Easy to explain and test. The history allows moving to FSRS later.

**Wrong options from the user's own words.** Model-generated options were rejected for now: they cost requests and need a new pipeline step.

**Reminders** use `flutter_local_notifications` with `timezone` and `flutter_timezone`: one weekly repeating, inexact notification per language, weekday and time (at most 4 times, so at most 56, below the iOS limit of 64). Reminders do not depend on progress, so nothing has to be cancelled when a portion is done. A `ReminderService` in `lib/data/services` reschedules on schedule or language changes and at startup. The text is generic because the word count is unknown when scheduling. Check the current plugin documentation before wiring platforms.

## Risks / Trade-offs

- [Checks come after new words, so a steady flow of new words postpones them] → accepted so checks never slow learning.
- [Another synonym is a correct translation but marked wrong] → hints and choice remain; gap-fill from texts is a later change.
- [Few saved words make the choice easy or absent] → hidden below four options.
- [Changing time zone moves day boundaries] → at most one day of shift.

## Migration Plan

Bump the schema to 10 and run steps per version: below 7 recreate; below 8 add context tables; below 9 add practice tables; at 9 add the reminder end time and count, so a saved reminder stays once a day at its time. `_recreate` drops the new tables first. No data conversion. Rolling back the app after upgrade is unsupported.
