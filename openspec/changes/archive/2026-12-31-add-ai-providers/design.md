# Design

## Context

See proposal.md - Why.

- Use cases depend on `LanguageModel`; settings depend on `ApiKeyVerifier` and `ModelCatalog`. `GeminiModel` implements all three.
- `ModelRequests` reads the model id from `SettingsRepository`, checks `hasApiKey()`, then calls the model.
- One key entry (`gemini_api_key`) and one preference (`model_id`) exist.
- `StepError` names are stored in the database.
- Parsers already validate every response; invalid output is retried once.

## Goals / Non-Goals

**Goals:** adding a provider means adding a description and, only if its API differs, an adapter. Use cases, blocs and widgets never branch on a provider id.

**Non-Goals:** a plugin system, provider SDK packages, and anything under Out of Scope in proposal.md.

## Decisions

### Provider descriptions
A domain model describes each provider: id, name, whether a key is required, key guide link, data notice, default model, base URL, and request quirks. Screens render from it.
Alternative: `switch` on an enum in widgets and repositories. Rejected, it spreads provider knowledge again.

### Three adapters
`GeminiModel` (existing), `AnthropicModel`, and one `OpenAiCompatibleModel` configured by the description for OpenAI, Mistral, DeepSeek, GLM and custom servers. All live in `data/services/ai/` and use `http`, with shared transport and error mapping.
Alternative: a class or SDK package per provider. Rejected as duplication and new dependencies.

### One session per request
`SettingsRepository` returns the current session: the active provider's `LanguageModel` together with its model id, or nothing when AI is not set up. `ModelRequests` uses it in place of the separate `hasApiKey()` and `modelId()` calls.
Alternative: a router implementing `LanguageModel`. Rejected: the model id is read before the router picks the provider, so a switch in between would pair them wrongly.

### Storage
Gemini keeps `gemini_api_key` and `model_id`, so no migration is needed. Other providers get `<id>_api_key` and `model_id_<id>`. The active provider and the custom address are preferences. A word added with no model chosen stores an empty model id; a later step overwrites it.

### Response format
Each description states one mode:
- **Schema:** the schema is sent natively, converted per adapter. OpenAI needs `additionalProperties: false`, every property required, and optional ones nullable. Anthropic accepts `minItems` of 0 or 1 only and no `maxItems`.
- **JSON only:** the schema is written into the system instruction and JSON mode is requested (DeepSeek, GLM).

A custom server starts in schema mode and repeats the request in JSON-only mode if the schema is rejected. Adapters drop `null` values so parsers see absent fields. Parsers keep enforcing limits.

### Request parameters
The new adapters send no `temperature`, since some models reject it. The output limit uses the parameter name the provider expects. Timeout stays 45 s for hosted providers and is 180 s for a custom server.

### Model lists
Each description filters the list to text models. A custom server's list is shown unfiltered. Manual entry covers missing or wrong lists.

### Names
`StepError` values keep their names to avoid a data migration; only their texts change. `LanguageModelException` stays the shared error set.

### Custom server safety
`http` is allowed only for loopback, private-range and `.local` hosts. Changing the address removes the saved key and model, so a key never reaches a new host.

## Risks / Trade-offs

- Provider APIs differ from what is known today → confirm each against its official docs when writing the adapter, and test with a real key.
- A provider has no free authenticated endpoint (GLM's model list is unconfirmed) → verify with a minimal generation request, and offer manual model entry.
- Small local models give poor transcriptions or gender → validation rejects malformed answers only; wrong facts are not detected.
- Reasoning models spend the output limit before answering → the response is reported as truncated; raise the limit for that provider if seen.
- Local network permission differs per OS version → test on real devices.

## Migration Plan

Ship in the order of tasks.md; each group leaves the app working, and a provider appears in the list only when its group is done. Rollback is reverting the group: Gemini's stored key and model are never rewritten.
