# Proposal

## Why

The app does not know how well the user speaks a studied language. Upcoming model-backed exercises need this to write prompts of the right difficulty, and only the user's own estimate is available. Managing languages also shares the first-launch screen, which has no room for per-language data.

## What Changes

- A self-assessed level for each studied language: A1, A1+, A2, A2+, B1, B1+, B2, B2+, C1, C1+ or C2. It is optional and changed only by the user.
- A new "My languages" screen: studied languages with their levels, add a language, hide a language.
- "Manage languages" in the drawer opens "My languages" instead of the selection grid.
- The selection grid stays for first launch, without a level question, and for adding a language.

## Capabilities

### New Capabilities

- `language-level`: the level scale, and setting, clearing and keeping a level per studied language.

### Modified Capabilities

- `studied-languages`: adding and hiding languages moves to the "My languages" screen.

## Impact

- New values in shared preferences; no database migration.
- Changes to the language repository, selection model and languages bloc, a new screen under `lib/ui/languages`, and the drawer.

## Out of Scope

- Using the level in prompts. No current exercise calls the model; the first one that does will read the level, taking B1 when it is not set.
- Word examples, which stay at intermediate level.
- Estimating or adjusting the level from practice results.
- Asking for the level on first launch.
- Sync with Google Drive.
