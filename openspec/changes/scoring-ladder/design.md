# Design

## Context

`scoreAnswer` already receives the exercise, but uses only the points of the result: +2, +1 or -4. Both exercises share the progress of a sense. A wrong typed answer is rejected and asked again, without limit. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:** the score reflects how deeply a sense is known; the user decides how deep is enough; one scale and one progress per sense.

**Non-Goals:** automatic choice of the exercise, sentence writing, a new memory model.

## Decisions

### Ladder

| Answer | Ceiling | Right at once | Right with help | Failed |
|---|---|---|---|---|
| Chosen from options | 3 | - | +1 | penalty of the exercise |
| Cards, typed | 6 | +2 | +1 | -4 |
| Fill the gaps, typed | 8 | +2 | +1 | -2 |

- Ceiling and penalty are properties of `ExerciseType`; the ceiling of a chosen answer overrides it.
- The result keeps its points 2, 1 and 0 as the quality of the answer, so second look and the session summary do not change.
- A right answer never lowers a score that is already above the ceiling.
- A wrong choice costs the penalty of its exercise, so a failure in context stays mild.
- Rejected: different points without ceilings (Cards alone would still reach 10), a separate score per skill (more data and screens), and smaller points for a slower pace (a helped answer would give nothing).

### Goal and extra repetitions

Both are stored per studied language in preferences, next to the control check. Defaults: both exercises, 0 extra. At least one exercise stays chosen. The goal is the highest ceiling among the chosen ones.

### Confirmations

A new column `confirmations` on senses counts typed right answers without help given while the score already equals the ceiling of the exercise. It returns to 0 when the score changes or the answer fails. `fullStreak` cannot be used: it runs across steps, so a streak built in Cards would satisfy the next step.

### Senses an exercise takes

A sense passed an exercise when its score is above the ceiling, or equals it with enough confirmations. An exercise takes a sense being learned when the sense has not passed it, or when it is the last chosen one. So Fill the gaps takes any sense, new ones included, and Cards lets a sense go once it passed.

Rejected: Fill the gaps taking only senses that passed Cards. The user may want to start with it. The price is that answering there moves a sense on without the extra repetitions of Cards.

The filter applies before a sense is chosen for a word. A sense answered today in the exercise passes it, so each exercise asks a word once a day. Control checks and repeat take senses in any chosen exercise.

### Learned

Score at the goal or above, two full answers in a row, and enough confirmations when the score equals the goal.

Changing the goal recomputes `learnedAt` for the language, for unmarked senses too: senses below a raised goal by score or full streak return to learning, after the app says how many marked ones do, and senses that reach a lowered goal are learned only with their confirmations done. Changing only the extra repetitions leaves learned senses learned.

### Rings

The fill is score divided by the goal, at most full. The check mark means learned. The number and the colours still follow the score. A word ring fills from the word score and shows the check mark when every marked sense is learned.

### Days per exercise, one score

Each exercise keeps its own next day for a sense, so the user can do both in a day. The score stays shared and rises once a day: recalling a word again minutes later says little about memory. `dueDay` is the day for an exercise that has not asked the sense, `dueDaysJson` holds the rest.

Rejected: both answers of a day giving points, which learns a sense in two sessions, and a score per exercise, which breaks the ladder.

### Day after a failure

A failed answer sets the next day to tomorrow. With penalties of 2, the interval of the new score could be 9 days.

### Attempts

- The bloc counts attempts and passes the number in `CardInput` and `GapInput`.
- The check handler decides: wrong and fewer than three, ask again; wrong on the third, score the new result `missed`.
- Recognising the right word in a wrong form moves from `GapSessionBloc` to the check, so that it does not spend an attempt.

### Schema

Version 18 adds `confirmations` and `dueDaysJson`. The existing upgrade recreates the database.

## Risks / Trade-offs

- [Fill the gaps skips the extra repetitions of Cards] -> the user's choice of exercise.
- [The database is recreated] -> accepted, there is no data to keep.
- [Extra repetitions at a score of 6 are 9 days apart] -> the setting says so.
- [Fill the gaps needs a network and a key] -> the user can choose Cards alone.
- [Leaving a session resets the attempts] -> accepted.
