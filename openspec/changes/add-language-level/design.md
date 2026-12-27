# Design

## Context

`LanguageSelectionScreen` serves both first launch and "Manage languages". Studied and active languages are kept in shared preferences by `LanguageRepository` and exposed as `LanguageSelection` through `LanguagesBloc`.

## Goals / Non-Goals

**Goals:** store a level per studied language and give managing languages its own screen.

**Non-Goals:** any prompt or exercise change.

## Decisions

- **Model:** a `LanguageLevel` enum in `domain/models` with eleven values, each with a label and a base level. An enum rules out "C2+", which a level plus a boolean would allow. A missing level is `null`; the B1 fallback is left to the first consumer, so that the screen can tell "not set" from B1.
- **Storage:** one preference per language, `level_<code>`, next to `studied_langs`. It is independent of the studied list, so hiding keeps it. A database table would add a migration for two values.
- **State:** `LanguageSelection` carries the levels of the studied languages and includes them in equality. `LanguagesBloc` gets one new event to set or clear a level. Adding and hiding reuse `LanguagesChosen`. A level change does not fire `studiedChanges`.
- **Screen:** `MyLanguagesScreen` lists languages as Material 3 list tiles. Tapping one opens an adaptive modal with choice chips for the six base levels, a plus switch, the description and "Hide language". One row of six chips plus a switch reads better than eleven chips. The switch is disabled with no level and at C2.
- **Selection grid:** kept for first launch. Opened from "Add language", it shows only languages not yet studied and adds the chosen ones.

## Risks / Trade-offs

- The level has no visible effect until a model-backed exercise exists → accepted; the descriptions and the list make clear what was saved.
- Self-assessment may be inaccurate → the user can change it at any time.

## Migration Plan

None. Existing installs have no level preferences, which reads as "not set".
