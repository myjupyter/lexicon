# Design

## Context

Words already store their studied and native language, and both prompts take the studied language as a parameter. English is fixed by a constant in the settings repository, and lemma uniqueness, category names, and all queries are global. The pipeline is generic: it knows subjects and steps, not words. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- Separate pools per language with one database and one queue.
- Keep language-specific behaviour in one place per concern.
- Keep the pipeline free of word and language concepts.

**Non-Goals:**
- A plug-in system for arbitrary languages.
- Preserving data.

## Decisions

**Language model.** `Language` gains `fr`, and the studiable set is `en` and `fr`. The native picker keeps offering `ru` and `en`. Flag and endonym are presentation and live in `ui/core`. Flags are painted by a widget, because emoji do not render on some iOS simulators. A separate `StudiedLanguage` type was rejected: it would duplicate `en`.

**Selection storage.** A `LanguageRepository` keeps the selected list and the active language in shared preferences and exposes a stream. An empty selection means the selection screen is shown. It replaces `SettingsRepository.studiedLanguage`.

**Switching.** The `WordsBloc` provider is keyed by the active language. A switch creates a new bloc, which resets filters and paging with no extra state handling. Handling a language change inside the bloc was rejected as more code for the same result.

**Drawer.** A Material 3 `Drawer` is the only switcher: an expandable "Languages" item lists the studied languages, collapsed by default. The app bar title shows the active language. A `NavigationDrawer` was rejected because its destinations cannot nest. A title dropdown was deferred until the extra taps prove annoying.

**Selection screen.** One screen serves first launch and "Manage languages". If the active language is deselected, the first selected one becomes active.

**Storage.** Schema version 5 drops and recreates all tables and removes older migration steps.
- `words` is unique on `(studiedLang, lemmaKey)`.
- `categories` gains `language` and is unique on `(language, nameKey)`.
- `words` gains `enteredKey`, lowercased in Dart, because SQLite `lower()` folds ASCII only. Keys also normalise `’` to `'`.

**Holding hidden languages.** `pipeline_runs` gains a nullable `lane`, set to the language code when the run is created. The worker asks which lanes are held and the store skips those runs when picking the next one. A run returns to pending after each successful step, so hiding takes effect between steps. Joining the words table inside the pipeline store was rejected because it ties the pipeline to words. Adding a language back calls `wake()`, not `resume()`, so retry counts and delays are kept.

**Prompts.** `ClassifyPrompt` picks its transcription and input rules from the studied language: General American for English; standard French, accent and elision rules for French. `GroupPrompt` needs no structural change. The response schema does not change.

**Messages.** The wrong-language text names the word's language.

## Risks / Trade-offs

- [French explanations may be weaker than English ones] → Check real words manually before calling the change done.
- [Parts of speech were chosen for English] → French fits the current list; revisit with the word forms research.
- [Recreating tables with foreign keys] → Drop dependent tables first and cover the upgrade with a test.

## Migration Plan

Upgrading recreates the database. The API key, model, and native language preferences are kept; the language selection screen appears once. There is no rollback.
