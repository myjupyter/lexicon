# Proposal

## Why

Learners need a quick way to capture an unfamiliar English word and get a clear explanation they can return to. This first slice delivers the core loop: type a word, get a structured AI breakdown, keep it on the device.

## What Changes

- Replace the template app with a Material 3 app: word list, add-word bottom sheet, word details, and settings.
- Add a word list (newest first, with an empty state) and a FAB that opens a bottom sheet with an autofocused text field. The request is sent only on Enter or the "Analyze" button, never while typing.
- Analyze the word with Gemini and wait for the result before saving (no pending state). On success, save the card locally and open its details.
- Word card: entered word, lemma, IPA transcription, and 1–5 senses, most common first. Each sense has part of speech, translations, meaning, free-text grammar notes, and 2–3 examples with translations. Translations are omitted when the native language equals the studied language.
- Input check: the model reports `ok`, `misspelled` (with a suggestion the user can accept), `not_a_word`, or `wrong_language`. Only `ok` is saved.
- Output check: transport (finish reason, empty response), JSON parsing, and semantic rules. Invalid results are never saved. A malformed or truncated response is retried automatically once, then the user gets a "Retry" button. Other errors (network, rate limit, key, region, safety) are shown without auto-retry.
- Duplicates: if the entered word or the returned lemma already exists, open the existing card instead of saving a copy.
- Word details: one card per sense with a part-of-speech chip and secondary-colored example translations. The entered form is shown when it differs from the lemma. Delete with confirmation.
- Settings: studied language fixed to English (shown, locked). Native language is Russian (default) or English. Gemini API key entry with paste, validation through a model-list request (invalid keys are not saved), and removal. Includes a free-tier data-use notice. Without a key, the FAB leads to settings.
- Layering: a word service (prompt, schema, validation, persistence) uses a provider-neutral language model contract with a Gemini implementation; the model is fixed in code (Flash-Lite). Services stay separate from Blocs.
- Storage: drift for words, secure storage for the key, shared preferences for languages.

## Capabilities

### New Capabilities
- `word-analysis`: Turning an entered word into a validated, structured learner's entry through a replaceable AI provider, including input and output checks, retry, and error reporting.
- `word-library`: Saving, listing, viewing, and deleting word cards locally, including duplicate handling.
- `app-settings`: Language preferences and Gemini API key management with validation and secure storage.

### Modified Capabilities
None.

## Impact

- **Code:** `lib/main.dart` is replaced by a new `lib/` structure; template widget test is replaced.
- **Dependencies:** `flutter_bloc`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `flutter_secure_storage`, `shared_preferences`, `http`, `uuid`, `url_launcher`; dev: `drift_dev`, `build_runner`, `mocktail`, `bloc_test`.
- **External:** Gemini API, called directly from the device with the user's key.
- **Platforms:** Android and iOS.

## Out of Scope

- Google Drive sync and any cloud storage.
- Choosing the studied language or the Gemini model; other AI providers.
- Search, editing a saved card, re-analyzing a saved word.
- Asynchronous or background analysis, offline queueing of words.
- Spaced repetition, quizzes, audio and pronunciation.
- Store publishing and release work.
