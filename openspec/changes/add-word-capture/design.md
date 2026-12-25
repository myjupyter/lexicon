# Design

## Context

The repository is the Flutter template app (`lib/main.dart` counter demo) with `material_ui` and `bloc` already declared. There are no specs, no data layer, and no network code. See proposal.md for motivation and scope.

Constraints:
- No backend. Every Gemini call goes from the device straight to the Gemini REST API with the user's own key.
- The free tier has low rate limits, so every request counts. Avoid requests that are not needed.
- Gemini can be unavailable in the user's region. That is a normal error, not a crash.

## Goals / Non-Goals

**Goals:**
- A thin, testable split between UI state (Blocs), business logic (services), and infrastructure (model adapter, database, key storage).
- The prompt and response contract live in one place and can be changed without touching the model adapter.
- Every failure the user can see maps to a typed error with a clear message and a defined action.

**Non-Goals:**
- Streaming responses, background work, and offline queues.
- A generic prompt-templating system. The prompt is built in plain Dart code.
- Supporting more than one studied language in the prompt logic beyond the `{studied}` placeholder.

## Decisions

### Layering

```
UI (screens, widgets)
  |
Blocs: WordsBloc, AddWordBloc, WordDetailsBloc, SettingsBloc
  |
Services
  WordService      prompt + schema, request, validation, retry, duplicates, save
  SettingsService  languages, API key (read/validate/save/remove)
  |
Infrastructure
  LanguageModel (abstract)  <--  GeminiModel
  WordRepository            <--  drift database
  KeyStore                  <--  flutter_secure_storage
  shared_preferences (languages)
```

- Services are plain Dart classes injected into Blocs through constructors and provided with `RepositoryProvider`. A service never depends on Flutter widgets, so it can be unit-tested with fakes.
- *Alternative:* logic inside Blocs. Rejected because the user explicitly wanted services separate from Blocs, and Blocs get hard to test once HTTP and DB calls live in them.

### LanguageModel contract

```dart
abstract interface class LanguageModel {
  Future<String> generateJson({
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  });
}
```

- It returns the raw JSON text and throws a sealed `LanguageModelException` with these subtypes: `InvalidKey`, `RateLimited`, `RegionUnsupported`, `Network`, `Blocked` (safety), `Truncated` (`MAX_TOKENS`), `EmptyResponse`, `ServerError`.
- `JsonSchema` is a small provider-neutral value type (type, properties, required, enum, items, min and max items). `GeminiModel` converts it to the Gemini `responseSchema` format.
- `GeminiModel` reads the key from `KeyStore` on every call, so a key change in settings applies immediately.
- The model id is a single constant (`gemini-flash-lite` alias, resolved to the current Flash-Lite id during implementation).
- *Alternative:* using an SDK package. Rejected: `google_generative_ai` is deprecated, and `firebase_ai` uses the developer's project instead of the user's key. A direct `http` POST to `generateContent` is small and keeps the dependency count low.

### Error mapping in GeminiModel

| Signal | Exception |
|---|---|
| HTTP 400 `API_KEY_INVALID`, 401, 403 permission | `InvalidKey` |
| HTTP 400 `FAILED_PRECONDITION` / "User location is not supported" | `RegionUnsupported` |
| HTTP 429 | `RateLimited` |
| HTTP 5xx | `ServerError` |
| `SocketException`, timeout | `Network` |
| `promptFeedback.blockReason` or `finishReason: SAFETY` | `Blocked` |
| `finishReason: MAX_TOKENS` | `Truncated` |
| no candidates or empty text | `EmptyResponse` |

### Prompt

Built by `WordService` from the current settings. `{studied}` and `{native}` are English language names (`English`, `Russian`). Exactly one of the `[with translations]` and `[no translations]` blocks is included, chosen in code depending on whether native equals studied.

System instruction:

```
You are a learner's dictionary for a {native}-speaking person
studying {studied}.

The user sends one {studied} word or short expression. First
classify it, then, only if it is valid, write a dictionary entry.

CLASSIFY the input into "status":
- "ok": a real {studied} word, inflected form, phrasal verb,
  or common fixed expression (e.g. "ran", "give up",
  "break a leg"). British and American spellings are both "ok".
- "misspelled": a likely typo of a real {studied} word. Put the
  corrected word into "suggestion". Use this only when the
  intended word is clear.
- "wrong_language": a real word, but not in {studied}.
- "not_a_word": anything else (random letters, numbers, a
  sentence, a personal name).
If status is not "ok", return only "status" (and "suggestion"
for "misspelled"). Do not write an entry.

WRITE THE ENTRY (status "ok" only):
- "lemma": the dictionary form. For an inflected form, give its
  base ("ran" -> "run", "mice" -> "mouse"). For an expression,
  the expression itself.
- "transcription": IPA of the lemma in slashes. For {studied}
  = English use General American.
- "senses": 1 to 5 distinct, commonly used meanings, most
  frequent first. Skip rare, archaic, and slang meanings unless
  they are the main meaning. Each sense:
  - "partOfSpeech": one of the allowed values.
  - "meaning": a short, simple explanation in {native}, one or
    two sentences. Do not just repeat the translation.
  - "grammar": brief notes in {native} that help a learner use
    the word: irregular forms, countability, typical
    prepositions or patterns. Empty string if nothing notable.
  - "examples": 2 or 3 natural, everyday {studied} sentences at
    an intermediate level, each using the word in this sense.
[with translations]
  - "translations": 1 to 3 common {native} equivalents for this
    sense, most common first.
  - each example has "translation": a natural {native}
    translation of the sentence.
[no translations]
  - Do not include "translations" or example translations.

Be concise and accurate. Never invent meanings.
```

User message: the trimmed input only, with no wrapping text. Input longer than 60 characters is rejected in the UI before any request.

Generation config: `temperature: 0.2`, `maxOutputTokens: 2048`, `responseMimeType: application/json`.

### Response schema

```
{
  type: object,
  required: [status],
  properties: {
    status:        { type: string,
                     enum: [ok, misspelled, wrong_language, not_a_word] },
    suggestion:    { type: string },
    lemma:         { type: string },
    transcription: { type: string },
    senses: {
      type: array, minItems: 1, maxItems: 5,
      items: {
        type: object,
        required: [partOfSpeech, meaning, grammar, examples
                   (+ translations)],
        properties: {
          partOfSpeech: { type: string,
                          enum: [noun, verb, adjective, adverb,
                                 pronoun, preposition, conjunction,
                                 interjection, determiner,
                                 phrasal_verb, idiom, phrase] },
          translations: { type: array, items: string,
                          minItems: 1, maxItems: 3 },
          meaning:      { type: string },
          grammar:      { type: string },
          examples: {
            type: array, minItems: 2, maxItems: 3,
            items: { type: object,
                     required: [sentence (+ translation)],
                     properties: {
                       sentence:    { type: string },
                       translation: { type: string } } }
          }
        }
      }
    }
  }
}
```

- Only `status` is required at the top level, because a response with any other status carries no entry.
- Two schema variants are built in code. In the no-translations variant, `translations` and `examples[].translation` are removed entirely, so the model cannot return them.
- `partOfSpeech` is an enum so the UI chip has a fixed set of values. The UI localizes the chip label.

### Validation and retry in WordService

```
generateJson
  |-- LanguageModelException
  |     Truncated, EmptyResponse  --> retryable
  |     everything else           --> surface immediately
  v
jsonDecode + map to DTO           --> failure = retryable
  v
semantic rules (status == ok):
  lemma, transcription non-empty
  senses 1..5, meaning non-empty, examples 2..3, sentence non-empty
  translations present  iff native != studied
  example translation present iff native != studied
status == misspelled: suggestion non-empty
                                  --> failure = retryable
  v
AnalysisResult (sealed): Analyzed(entry) | Misspelled(suggestion)
                         | WrongLanguage | NotAWord
```

- A retryable failure triggers one automatic retry. If the retry also fails, the service throws `InvalidModelOutput`, and the UI shows "Retry", which starts a fresh attempt with its own single auto-retry.
- `ServerError` is not auto-retried, per the agreed rule that only unparseable or invalid output is retried.

### Duplicate handling

1. Before the request: look up the trimmed, lowercased input against stored `lemma` and `enteredWord`. On a match, return `AlreadySaved(id)` without calling the model.
2. After a successful analysis: look up the returned `lemma` the same way. On a match, discard the new result and return `AlreadySaved(id)`.

The UI opens the existing card and shows a snackbar: "This word is already in your dictionary."

### Data model (drift)

```
words
  id             TEXT PK (uuid v4)
  entered_word   TEXT NOT NULL
  lemma          TEXT NOT NULL
  lemma_key      TEXT NOT NULL UNIQUE  -- lowercased lemma, for duplicates
  transcription  TEXT NOT NULL
  studied_lang   TEXT NOT NULL          -- 'en'
  native_lang    TEXT NOT NULL          -- 'ru' | 'en'
  senses_json    TEXT NOT NULL          -- validated senses array
  model_id       TEXT NOT NULL
  created_at     INTEGER NOT NULL       -- epoch ms
```

- Senses are stored as validated JSON in one column and mapped to typed Dart classes on read. *Alternative:* separate `senses` and `examples` tables. Rejected for now: senses are never queried on their own, they are always read and written together with the word, and a later migration to tables is straightforward.
- `lemma_key` is unique and scoped to one studied language. That is enough while English is the only one. Adding languages later requires a composite unique key `(studied_lang, lemma_key)`.

### Settings storage

- API key: `flutter_secure_storage` (Keychain on iOS, Keystore-backed on Android).
- Native language: `shared_preferences`, key `native_lang`, default `ru`.
- Key validation: `GET https://generativelanguage.googleapis.com/v1beta/models` with the key in the `x-goog-api-key` header. 200 means the key is valid and gets saved. Any other result maps through the same error table and nothing is saved.

### Dependencies

`flutter_bloc`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `flutter_secure_storage`, `shared_preferences`, `http`, `uuid`, `url_launcher` (opens the "How to get a key" page). Dev: `drift_dev`, `build_runner`, `mocktail`, `bloc_test`.

## Risks / Trade-offs

- [The model ignores schema limits such as `maxItems`] → The semantic validation layer enforces them and triggers a retry.
- [Free-tier quota is used up by retries] → At most two requests per user action. Duplicates are checked before any request.
- [Gemini error payloads change shape] → Mapping relies on HTTP status first and message text second, and an unknown error falls back to `ServerError`.
- [Model id gets deprecated] → It is a single constant, so the fix is a one-line change.
- [Senses stored as JSON can drift from Dart classes] → Senses are validated on write and the record is versioned by `model_id`. A schema change ships with a drift migration.
- [The key is visible in the request URL] → Send it in the `x-goog-api-key` header instead of the query string, and do not log requests.

## Migration Plan

Not applicable: this replaces the template app, and there is no user data yet.

## Open Questions

- Proper nouns (`London`) are classified as `not_a_word` by default. Revisit if users ask for them.
- The transcription uses General American by default. A British option is a one-line prompt change.
