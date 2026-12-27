# Design

## Context

The scheduler, `PracticeSession` and the review pipeline do not depend on the exercise type. A pipeline run is unique per subject and type, and `insertRun` replaces it. The main `PipelineWorker` takes every run type except the review ones. Language levels are stored but have no consumer yet.

## Goals / Non-Goals

**Goals:** generate through the pipeline engine; add no tables; leave a single place where a cache can be added later.

**Non-Goals:** deciding how sentences are cached or linked to words.

## Decisions

**Preparation is its own pipeline.** Run type `prepare_gaps`, subject (`practice`, language code). Each `generate` step requests at most 10 words, so a large portion does not truncate the response; it appends a `ready` step whose argument holds the usable tasks. When the run is done the tasks are read into the session and the run is deleted.
- Alternative: a direct request, as `TextTranslator` does. Rejected to keep the retry and error handling of the engine.
- Alternative: a sentence table. Rejected until caching is designed.

**Third worker.** It owns `prepare_gaps`, so preparation never waits for the word queue. The main worker excludes that type. It is not connected to resume triggers: leftover preparation runs are deleted at app start, and leaving the screen deletes the run, which the engine already handles as a discarded result.

**Retry policy for a waiting user.** Two immediate attempts for invalid output and server errors, one for everything else. No delayed retries. Enrichment delays of 60 to 180 seconds would freeze the screen.

**Task format.** Per word: `sentence` with the gap written as `___`, `answer` (contiguous, in the form used), `translation`, `distractors` (three). The request sends id, headword, part of speech, meaning of the chosen sense and the level. Sense selection is shared with `cardQuestion`. Checks are local and pure.

**Answers reuse the review pipeline.** `ExerciseType.gaps` with a `GapCheckHandler`. The step input carries the expected answer, so checking needs no stored sentence. Translation help maps to the result `hinted`; no new result values.

**Wrong form is a message, not a result.** If the typed text is not the answer but equals the headword or a stored form (details forms, conjugation), the card says to change the form. A wrong typed answer already scores nothing.

**Options from the model.** Unlike Cards, a request is made anyway, and saved headwords would not match the form in the sentence.

**Cache seam.** The preparation use case takes word ids and a level and returns tasks. A cache would sit behind it and request only the missing ones.

**One reminder, stored in preferences.** `PracticeSchedule` becomes `PracticeSettings` (portion size), and a `PracticeReminder` (enabled, weekdays, count, from, to) takes over the reminder fields. It is a single app-wide value, so it needs no table. The old day and reminder columns of `practice_schedules` stay unused and are written with their defaults, which avoids a migration.
- Alternative: a new table and dropping the columns. Rejected as a schema bump with no gain.

**Days only on the reminder.** Exercises have no practice days, so portions no longer depend on the weekday. `Reminders` no longer reads schedules or hidden languages and reschedules only when the reminder changes. At most 7 days x 4 times = 28 notifications, below the iOS limit of 64.
- Alternative: practice days per exercise next to the reminder. Rejected: the user decides when to practise; the reminder only nudges.

**One control check, stored in preferences.** It is a single value like the reminder. While none is saved, the shortest interval of the saved schedules is taken.

**Carry-over once.** While no common reminder is saved, it is derived from the saved schedules and then stored.

**Payload.** The notification carries no language; a tap opens practice for the active one.

## Risks / Trade-offs

- [Several words fit a gap] → the prompt demands one answer, the word list narrows the choice, translation and options help.
- [The word list lets the last words be guessed by elimination] → accepted.
- [Local checks cannot tell that a sentence is bad or a distractor also fits] → accepted; a second verifying request can be added as a step.
- [A stored form may be missing, so the wrong-form message is not shown] → the answer is just reported wrong, without penalty.
- [An interrupted session is generated again and costs requests] → accepted until caching exists.
- [A notification may arrive when nothing is due] → accepted: extra practice is always available.
- [Different times per language are lost] → accepted for one simple setting.

## Migration Plan

No schema change. The carry-over above runs on the first start. After a rollback the old columns hold defaults, so every day is a practice day and reminders are off.
