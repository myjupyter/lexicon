# Design

## Context

See proposal.md - Why. `GeminiModel.modelId` is a constant used for requests and stored in `words.model_id`. A key is verified with `models.list`, which checks neither billing nor project access. `LanguageModelException` maps to `StepError`, stored by name. `SettingsBloc` holds both language and key state.

## Goals / Non-Goals

**Goals:** choose a model at run time; detect on demand that the key cannot generate; keep saving a key free of generation requests.

**Non-Goals:** a provider abstraction beyond the existing `LanguageModel` interfaces; caching the model list between visits.

## Decisions

### Separate screen and bloc
`AiModelScreen` with `AiModelBloc` in `lib/ui/settings/`. Key events move out of `SettingsBloc`, which keeps the language only. The key dialog stays and uses the new bloc. One bloc for both screens was rejected: model loading and check states do not belong to the language screen.

### The model id is a request parameter
`generateJson` receives the model id; `ModelRequests` reads it from `SettingsRepository` for every request, next to the key check. Alternative: `GeminiModel` reads preferences itself. Rejected, because the caller also needs the id to record it.

`words.model_id` is updated when a step succeeds, so it names the model that last wrote content.

### Text model filter
Keep models whose `supportedGenerationMethods` contain `generateContent`, whose name starts with `gemini-`, and whose name has none of: `image`, `tts`, `audio`, `live`, `embedding`, `robotics`, `computer-use`, `omni`. The API has no field for modality or structured output, so this is a heuristic. A hard-coded allow list was rejected: it goes stale with every release. All pages of the list are read.

### Ping check
One `generateContent` call to the chosen model, asking for a tiny JSON reply with a response schema, so it also proves the model accepts structured output. HTTP 200 is success; the reply text is ignored, so a truncated answer still passes.

### Error mapping
| Response | Result |
|---|---|
| 401, 402, 403, 400 `API_KEY_INVALID` | `InvalidKey` |
| 404 | new `ModelUnavailable` |
| 400 location or failed precondition | `RegionUnsupported` (unchanged) |
| 429 | `RateLimited` (unchanged) |
| other | `ServerError` (unchanged) |

During a check, any other 400 also means `ModelUnavailable`. `ModelUnavailable` becomes `StepError.modelUnavailable`: a queue failure, not retried, fixed in settings. Reusing `InvalidKey` for 402 avoids a new state the user asked not to have.

### Resumption
The `keySaves` stream becomes a provider change stream that emits on key save, model selection, and a successful check. `ResumeTriggers` listens to it as before.

## Risks / Trade-offs

- [A listed model rejects the request] → the check reports it; the queue pauses with a model reason.
- [The name filter hides or shows the wrong models] → verify against the real list during implementation.
- [Status codes come from documentation written mainly for another Gemini API surface] → unknown codes fall back to the generic server message.
- [403 can mean project or region trouble] → the shared message mentions key and balance only; accepted.
- [The check spends one request of the user's quota] → it runs only on tap.
