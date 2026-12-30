# Proposal

## Why

Lexicon works only with Google Gemini. Users who have a key for another provider, cannot use Gemini in their region, or run their own model cannot use the app. The provider name is also written into screens and messages, so adding one means editing unrelated code.

## What Changes

- The user can choose one active provider for the whole app: Google Gemini, OpenAI, Anthropic, Mistral, DeepSeek, GLM, or a custom OpenAI-compatible server.
- The API key and the chosen model are kept per provider, so switching back needs no re-entry.
- Each provider keeps the same mechanics: enter and verify a key, choose a model the provider lists, check the connection.
- A custom server takes an address and an optional key. A model id can be typed by hand when the list cannot be loaded.
- Messages become provider-neutral ("AI"). A provider is named only where its key, guide or data handling is meant.
- Nothing outside the provider layer depends on a specific provider.
- Existing users keep Gemini, their key and their model without doing anything.

## Capabilities

### New Capabilities

- `ai-providers`: choosing the active provider, per-provider settings, custom servers, and uniform behavior across providers.

### Modified Capabilities

- `app-settings`: key entry, verification, removal, guidance, AI model screen, model selection and connection check apply to the active provider.
- `word-analysis`: region and missing-setup messages no longer assume Gemini or a key.
- `word-enrichment`: the queue pauses while AI is not set up and resumes when the provider changes.
- `practice-gap-fill`: preparation asks to set up AI instead of asking for a key.

## Impact

- `lib/data/services/ai/`: new adapters next to the Gemini one.
- `lib/data/repositories/settings_repository.dart`, `lib/data/services/local_storage/key_store.dart`: per-provider storage.
- `lib/domain/models/language_model.dart`, model requests in `lib/domain/use_cases/`.
- AI model screen, key dialog, model picker and messages in `lib/ui/`.
- iOS, macOS and Android local network permissions.
- `README.md`, `AGENTS.md`, `docs/design_guide.md`.
- No database migration and no new package expected.

## Out of Scope

- Different providers or models for different tasks.
- Several custom servers.
- Streaming, usage or cost tracking.
- Signing in to a provider instead of using a key.
- Running a model on the device.
- Web builds (browser cross-origin limits).
- Tuning prompts per provider.
