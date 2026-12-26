# Design

## Context

`PipelineRun.wordId` references `words` with a cascade, `PipelineStore.findRunForWord` assumes one run per word, and `WordQueue` chooses the first step of enrichment itself. The worker is otherwise generic. See proposal.md.

## Goals / Non-Goals

**Goals:** a new pipeline over a new kind of object needs no change to the engine or its tables.

**Non-Goals:** several queues. A later sync change is expected to add one, so that a storage failure and a model failure do not pause each other.

## Decisions

### Subject instead of word

`Subject(type, id)`; `pipeline_runs` stores `subject_type` and `subject_id`, unique together with `type`. Inserting a run replaces the previous one for the same three values.

*Alternative:* a nullable column per object type. Rejected: every new type would change the table.

### Pipeline definition

`PipelineDefinition { type, subjectType, firstSteps, handlers }`. The worker finds a handler by run type, then step kind, so two pipelines may use the same step name. An unknown type fails that run as unexpected.

### Deletion

Without a foreign key, `WordRepository.delete` removes the word and its runs in one transaction. This covers both user deletion and duplicate removal. A result that arrives for a removed run is already ignored by the worker.

### Word state

Word queries join only runs with subject type `word` and type `enrich`, so later pipelines cannot duplicate rows or change the shown state.

## Risks / Trade-offs

- [A future object is deleted without removing its runs] → its repository owns that, as for words; handlers discard runs whose subject is missing.

## Migration Plan

Schema version 3 rebuilds `pipeline_runs`, setting `subject_type = 'word'` and `subject_id = word_id`. `pipeline_steps` is untouched; foreign keys are off during migration, so rebuilding does not cascade.

The current `onUpgrade` drops `words` on every upgrade. Limit that to `from < 2`. There is no downgrade.
