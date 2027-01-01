# Pipelines

Background work is a queue of runs and steps stored in SQLite. `PipelineWorker` executes one step at a time through its `StepHandler`.

## Workers

```mermaid
flowchart LR
    Store[("PipelineStore<br/>pipeline_runs, pipeline_steps")]
    subgraph Main["main worker"]
        E[enrich]
        C[conjugate]
        T[translate]
    end
    subgraph Review["review worker"]
        RC[review_cards]
        RG[review_gaps]
    end
    subgraph Gap["gap worker"]
        G[prepare_gaps]
    end

    WordQueue --> Main
    Reviews --> Review
    GapPreparation --> Gap
    Main & Review & Gap <--> Store
    Triggers["ResumeTriggers<br/>network, provider, languages"] --> Main
```

## Steps

```mermaid
flowchart LR
    subgraph enrich
        classify -->|ambiguous| choose
        classify --> group
        choose -->|user picks| group
        group --> match --> details --> mark
        refill --> group
    end
    subgraph conjugate
        conj[conjugate]
    end
    subgraph translate
        tr[translate]
    end
    subgraph review["review_*"]
        answer --> check --> score
    end
    subgraph prepare_gaps
        generate --> ready
    end
```

`group` and `details` run once per word group, `match` once per linked text, `generate` once per 10 words.

- Steps name a group by its id (`group`, `details`, `conjugate`) and a text link by its id (`match`).
- `mark` is a local step: when no sense is marked, it marks the senses met in saved texts, otherwise the first one. Every path that queues enrichment steps ends with it.
- When an `enrich` run is done, the word records the model that filled it and gets its stable id.
- The sense to ask is chosen when the question is built. It travels in the step arguments of `review_*` and in each gap task, up to `score`.

## Run status

```mermaid
stateDiagram-v2
    [*] --> pending
    pending --> running
    running --> pending: next step or retry
    running --> done: no steps left
    running --> needsInput: StepNeedsInput
    running --> failed: WordFailure, no attempts left
    running --> [*]: StepDiscarded
    needsInput --> pending: user input
    failed --> pending: retry
    done --> pending: new steps
```

A `QueueFailure` (network, key, rate limit) with no attempts left keeps the run `pending` and pauses the worker until `resume()`.

## Adding a word

```mermaid
sequenceDiagram
    participant B as Bloc
    participant Q as WordQueue
    participant DB as SQLite
    participant W as PipelineWorker
    participant H as StepHandler
    participant AI as LanguageModel

    B->>Q: add(word)
    Q->>DB: word + run (classify)
    Q-)W: wake()
    Q-->>B: AddedWord
    loop unfinished steps
        W->>DB: next run and step
        W->>H: execute()
        H->>AI: generateJson()
        AI-->>H: JSON
        H-->>W: StepResult
        W->>DB: content, new steps, status
    end
    DB-->>B: Drift stream updates
```
