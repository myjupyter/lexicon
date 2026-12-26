# Proposal

## Why

Settings show only the API key and a help link. The user cannot choose a model, and saving a key cannot tell whether it can actually generate: an exhausted balance surfaces as a generic server error.

## What Changes

- Settings get an "AI model" entry that opens a separate screen with the provider (Google Gemini), the API key, the key guide link, the data notice, a model picker, and a "Check" button.
- The model list is requested from the provider and limited to text models. The chosen model is remembered; the default stays `gemini-3.5-flash-lite`.
- "Check" sends one minimal ping request to the chosen model with the saved key.
- A rejected key and an exhausted balance share one message.
- An unavailable model pauses the queue with its own reason.
- Unfinished words are completed with the currently chosen model.
- Choosing a model or passing a check resumes waiting words.
- "Open settings" actions for key and model problems lead to the new screen.

## Out of Scope

- Providers other than Google.
- Showing balance, quota, or prices.
- Telling apart "invalid key" from "no credit".
- A different model per word or per step.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `app-settings`: AI model screen, model selection, connection check, and the shared key message.
- `word-analysis`: the message for a rejected key or missing credit, and the unavailable model reason.
- `word-enrichment`: which model finishes waiting words, when the queue pauses, and when it resumes.

## Impact

- UI: `lib/ui/settings/`, key and model error texts, "Open settings" navigation.
- Data: `GeminiModel` (model list, ping, error mapping), `SettingsRepository` (chosen model).
- Domain: the `LanguageModel` contract takes a model id; new error kind.
- Gemini API: `models.list` and `generateContent`. No new packages and no database migration.
