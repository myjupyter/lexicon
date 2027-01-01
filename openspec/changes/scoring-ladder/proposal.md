# Proposal

## Why

Every exercise gives the same points, so a sense can be learned by recalling its translation over and over, without ever meeting it in context. Failures cost the same whatever was asked, a typed answer can be retried without limit, and the user has no say in what "learned" means.

## What Changes

- Each exercise raises a score only up to its ceiling: choosing from options 3, Cards 6, Fill the gaps 8. The scale stays 0 to 10.
- A failure costs 4 in Cards and 2 in Fill the gaps, and the sense returns the next day.
- The user chooses, for each studied language, which exercises make up the ladder. The highest ceiling among them is the goal: 6 or 8. Unchosen exercises are not offered.
- The user can ask for 0 to 3 extra right answers at a step before a sense moves on.
- Cards stops asking a sense that passed it; Fill the gaps takes any sense being learned, new ones included.
- A sense is learned when it reaches the goal with its confirmations.
- Rings fill towards the goal and show a check mark when learned.
- Each exercise has its own practice days; the score rises once a day.
- An exercise with nothing to offer says when its next words come.
- A typed answer has three attempts. A right answer on the second or third counts as helped, and a third wrong one fails.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `practice-scheduling`: ceilings, penalties, the goal, extra repetitions, the steps of the ladder and the practice screen.
- `sense-learning`: score rings against the goal.
- `practice-cards`: three typed attempts.
- `practice-gap-fill`: three typed attempts.

## Impact

Scoring, portion composition, practice settings, the practice screen, score rings, the two answer checks, both session blocs and screens, and their tests. Senses get a new column and the local database is recreated; there are no users whose data to keep. No new requests to the language model.

Depends on `senses-progress`: the delta specs modify requirements it introduces, so it has to be archived first.

## Out of Scope

- The sentence writing exercise.
- Choosing the exercise automatically or a shared daily practice: each exercise keeps its own portions.
- Different extra repetitions for each step.
- Changes to the intervals and to "I forgot this word".
