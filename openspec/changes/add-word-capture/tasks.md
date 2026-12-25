# Tasks

Every task finishes with `flutter analyze` (no issues) and `flutter test` (all pass), then a commit with a short message.

## 1. Setup

- [x] 1.1 Initialize a git repository with the existing `.gitignore` and make an initial commit of the template project; verify `git log` shows one commit
- [x] 1.2 Add dependencies from design.md (`flutter_bloc`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `flutter_secure_storage`, `shared_preferences`, `http`, `uuid`, `url_launcher`; dev `drift_dev`, `build_runner`, `mocktail`, `bloc_test`); verify `flutter pub get` succeeds
- [x] 1.3 Create the `lib/` folder layout (domain, data, services, features per screen, app) and replace the counter demo with an empty Material 3 `MaterialApp` showing a placeholder word list; replace the template widget test with one that finds the placeholder; verify both checks pass

## 2. Domain model and schema

- [x] 2.1 Add domain types: `WordEntry`, `Sense`, `Example`, `PartOfSpeech` enum, `Language` (`en`, `ru`), and the sealed `AnalysisResult` (`Analyzed`, `Misspelled`, `WrongLanguage`, `NotAWord`, `AlreadySaved`); verify unit tests for equality and JSON round-trip of `WordEntry`
- [x] 2.2 Add the provider-neutral `JsonSchema` value type and the `LanguageModel` interface with the sealed `LanguageModelException` subtypes from design.md; verify a unit test serializes a sample `JsonSchema` to the expected map

## 3. Gemini adapter

- [x] 3.1 Implement `GeminiModel.generateJson`: POST to `generateContent` with system instruction, user message, generation config, and the converted `responseSchema`; send the key in the `x-goog-api-key` header; verify with a mocked `http.Client` that the request body and headers match design.md and no key appears in the URL
- [x] 3.2 Map responses to exceptions per the design table (invalid key, region, 429, 5xx, network/timeout, safety, `MAX_TOKENS`, empty); verify one unit test per row
- [x] 3.3 Implement key verification (`GET /v1beta/models` with header key) returning success or the mapped exception; verify unit tests for 200, invalid key, region, and offline

## 4. Settings

- [x] 4.1 Implement `KeyStore` over `flutter_secure_storage` and `SettingsService` (native language in `shared_preferences`, default `ru`; save key only after successful verification; remove key; masked key showing last 4 characters); verify unit tests with fakes for default language, persistence, rejected invalid key, and removal
- [x] 4.2 Build `SettingsBloc` and the settings screen: locked studied language, native language picker, API key tile with dialog (paste, save, remove, error messages), "How to get a key" link, free-tier notice; verify `bloc_test` cases and a widget test that saving an invalid key shows the error and keeps the tile unset

## 5. Local storage

- [x] 5.1 Define the drift `words` table and database per design.md, with a unique `lemma_key`; run `build_runner`; verify the generated code compiles and an in-memory database test inserts and reads a row
- [x] 5.2 Implement `WordRepository` (insert, list newest first, get by id, find by lemma key, delete) mapping `senses_json` to domain types; verify in-memory tests for ordering, duplicate lookup, delete, and the unique constraint

## 6. Word service

- [x] 6.1 Implement the prompt builder: system instruction with `{studied}`/`{native}` and the translations or no-translations block, the two schema variants, and the generation config; verify unit tests that the ru/en prompt contains the translations block and the en/en prompt and schema contain no translation fields
- [x] 6.2 Implement response parsing and semantic validation per design.md; verify unit tests for a valid ok response, each non-ok status, missing suggestion, too few examples, unexpected translations, and malformed JSON
- [x] 6.3 Implement `WordService.analyze`: input limits (empty, more than 60 characters), pre-request duplicate check, model call, one automatic retry for retryable failures only, post-analysis lemma duplicate check, save on success; verify unit tests with a fake `LanguageModel` for auto-retry success, double failure (`InvalidModelOutput`), no retry for rate limit and server error, both duplicate paths, and no request without a key

## 7. Word list and add flow

- [ ] 7.1 Build `WordsBloc` and the word list screen: newest first, lemma, transcription, preview (translations or meaning start), empty state, settings icon, FAB; FAB without a key prompts to open settings; verify `bloc_test` cases and widget tests for the empty state, ordering, and the no-key prompt
- [ ] 7.2 Build `AddWordBloc` and the add bottom sheet: autofocused field, submit on keyboard action or Analyze, locked non-dismissible sheet with progress during a request, inline messages for misspelled (accept suggestion), wrong language, not a word, invalid output (Retry), network (Retry), rate limit, invalid key and region (open settings), too long input; verify `bloc_test` for each outcome and a widget test that the sheet cannot be dismissed while loading
- [ ] 7.3 On success or `AlreadySaved`, close the sheet and open the word details (with the "already in your dictionary" snackbar for duplicates), and refresh the list; verify a widget test of the full add path with a fake service

## 8. Word details

- [ ] 8.1 Build `WordDetailsBloc` and the details screen: lemma, transcription, "entered as" line when it differs, one M3 card per sense with a part-of-speech chip, translations, meaning, grammar (hidden when empty), examples with secondary-colored translations (hidden when absent); verify widget tests for the ru/en and en/en cards and the "entered as" line
- [ ] 8.2 Add delete with a confirmation dialog that returns to the list; verify widget tests for confirm (word gone from list) and cancel (word kept)

## 9. Integration check

- [ ] 9.1 Run the app on an Android emulator or iOS simulator with a real Gemini key: add "ran" (opens "run"), add "run" again (duplicate notice), add "recieve" (suggestion), switch the native language to English and add a word (no translations), restart (words persist), delete a word; verify every step behaves as the specs describe
- [ ] 9.2 Run `openspec validate add-word-capture --strict`; verify it reports the change as valid

## Workflow follow-up

- Archive the change after review with the OpenSpec archive workflow.
