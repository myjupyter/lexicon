# Design

## Context

`AnalyzeWord` makes one request while the add sheet waits, and saves only a complete entry. `words` stores one transcription and a flat `senses_json`. There is no stable release, so stored words may be discarded. See proposal.md and `docs/arch_guide.md`.

## Goals / Non-Goals

**Goals:** an engine that knows nothing about words; new pipelines and steps without engine changes; no request repeated for work already saved.

**Non-Goals:** background execution, parallel requests, step dependency graphs, staging content for regeneration.

## Decisions

### Database is the queue

A single worker reads the oldest `pending` run and executes its first unfinished step. Events only wake it; a wake while it is busy is remembered.

```
add / start / resume / online / key saved / retry
                    |
                    v
                  wake --> worker --> step handler --> repository
```

*Alternatives:* periodic scanning (wasted work, delay); an in-memory queue (lost on restart).

### Engine and steps

The engine (`domain/use_cases/pipeline/`) picks runs, calls a handler registered by step kind, and records the outcome. A handler reads from the database and returns a result: success (content writes, plus optional new steps), word failure, queue failure, needs input, or discard. The engine applies content, new steps and status in one transaction. A run whose word is gone is discarded.

Pipeline `enrich`: step `classify`, which appends one `group` step per returned group. A later pipeline is a new run type with its own steps.

### State

```
pipeline_runs   id, word_id (cascade), type, status, error_code,
                suggestion, created_at
pipeline_steps  run_id, position, kind, argument, status, error_code,
                attempts, next_attempt_at

pending --> running --> done
               |------> failed
               |------> needs_input
               +------> pending   (queue failure, error_code set)
```

State is explicit rather than derived from content, so that future pipelines can track work on words that already have content. On start, `running` returns to `pending`.

### Retry policy

The engine retries; handlers only report what failed. Each step kind declares, per error, a policy:

```
RetryPolicy(maxAttempts, backoff, baseDelay, maxDelay)
backoff: none | fixed | linear | exponential
```

`maxAttempts` includes the first one. A new strategy is a new backoff value and does not change the engine. Policies are set in code; there is no settings screen. *Alternative:* one policy per step, rejected because a bad response and a rate limit need different delays.

| Error | Attempts | Delays | When exhausted |
|---|---|---|---|
| invalid output | 2 | none | run `failed`, continue |
| `ServerError` | 4 | exponential: 5, 10, 20 s | pause |
| `RateLimited` | 4 | linear: 60, 120, 180 s | pause |
| `Network` | 1 | - | pause |
| `InvalidKey`, missing key, `RegionUnsupported` | 1 | - | pause |
| `Blocked` | 1 | - | run `failed`, continue |

`attempts` and `next_attempt_at` are stored on the step, so adding a word does not cut a delay short. App start, restored network, a saved key and manual retry reset both. Delays are capped at 5 minutes and need no jitter with a single client.

### Failure handling

While a step waits for its next attempt the queue waits with it, since those errors come from the provider. A paused run stays `pending` with its `error_code`. The provider error does not tell a per-minute limit from a daily one, so attempts are bounded.

### Data

`words`: `id, entered_word, lemma?, lemma_key? (unique), studied_lang, native_lang, groups_json?, model_id, created_at`. A group is `{partOfSpeech, transcription, senses[]?}`; `senses` is absent until its step succeeds. Sense fields are unchanged apart from part of speech moving to the group. Groups stay in JSON because they are always read with the word.

### Prompts

- `classify`: status, suggestion, lemma, `groups[]` of `{partOfSpeech, transcription}`. Two groups share a part of speech only when pronunciation differs ("lead").
- `group`: given lemma, part of speech and transcription, returns up to 6 senses. Extra senses are trimmed, not retried.
- `maxOutputTokens` rises from 2048 to 4096.

### UI and triggers

Blocs subscribe to drift streams instead of reloading. A queue-status stream feeds a `MaterialBanner`. App lifecycle and `connectivity_plus` (new dependency) events wake the worker. Connectivity is only a hint; the request decides.

## Risks / Trade-offs

- [More requests per word] → accepted; finished steps are never repeated.
- [A server error tied to one word keeps blocking the queue] → the user can delete the word; revisit if seen.
- [Groups returned by `classify` are poor] → validate uniqueness of (part of speech, transcription) and check real words manually.
- [The model returns a lemma already saved] → delete the new word before any group request.

## Migration Plan

Schema version 2 drops `words` and creates the three tables. No rollback: there is no released version.
