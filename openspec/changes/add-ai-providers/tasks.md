# Tasks

Every group ends with `flutter analyze` and `flutter test` passing and a short commit.

## 1. Abstraction and neutral texts

- [x] 1.1 Add the provider description model and the Gemini description; make key storage and model preference per provider, keeping Gemini's existing names. Verify with repository tests that a saved Gemini key and model are still read
- [x] 1.2 Replace `hasApiKey()` and `modelId()` in model requests with the session from `SettingsRepository`. Verify with use case tests that no request is sent while AI is not set up
- [x] 1.3 Make messages in `lib/ui/` neutral, take provider name, key guide and data notice from the description, and update `docs/design_guide.md`. Verify widget tests pass and `grep -rn Gemini lib/ui lib/domain/use_cases` finds nothing
- [x] 1.4 Commit group 1

## 2. Provider choice and OpenAI

- [x] 2.1 Extract the shared transport and error mapping from `GeminiModel`. Verify the existing adapter tests pass unchanged
- [x] 2.2 Add `OpenAiCompatibleModel` with key check, filtered model list, connection check and native schema, confirmed against OpenAI's docs. Verify with adapter tests for requests, errors and schema conversion
- [x] 2.3 Store the active provider and emit a change that resumes the queue. Verify with tests for switching and switching back
- [x] 2.4 Add the provider picker to the AI model screen, the "choose a model" state and manual model entry; discard pending results on switch. Verify with bloc and widget tests
- [ ] 2.5 Check OpenAI with a real key: save, list, check, add a word, fill the gaps
- [x] 2.6 Commit group 2

## 3. Mistral, DeepSeek, GLM

- [ ] 3.1 Add the JSON-only response mode. Verify with adapter tests that the schema is in the instruction and invalid answers are retried once
- [ ] 3.2 Confirm each provider's key check, model list, response format and limit parameter against its official docs; add the three descriptions and filters. Verify with adapter tests
- [ ] 3.3 Check each of the three with a real key, as in 2.5
- [ ] 3.4 Commit group 3

## 4. Anthropic

- [ ] 4.1 Add `AnthropicModel` using Anthropic's current docs for headers, model list, structured output and stop reasons. Verify with adapter tests for requests, errors, refusal, truncation and schema conversion
- [ ] 4.2 Add the description and check with a real key, as in 2.5
- [ ] 4.3 Commit group 4

## 5. Custom server

- [ ] 5.1 Store the address, enforce the `http` rule and clear key and model when it changes. Verify with repository tests for local, public and changed addresses
- [ ] 5.2 Add optional key, 180 s timeout, unfiltered model list and fallback to JSON-only mode. Verify with adapter tests
- [ ] 5.3 Add the address field and its errors to the AI model screen. Verify with widget tests
- [ ] 5.4 Add local network permissions for iOS, macOS and Android as current platform docs require. Verify on a real phone against a server on the same network
- [ ] 5.5 Check with Ollama: save the address, choose a model, add a word
- [ ] 5.6 Update `README.md` and `AGENTS.md` to describe the providers. Verify no text still says only Gemini is supported
- [ ] 5.7 Commit group 5
