# Design

## Context

`ClassifyPrompt` picks rules with `studied == Language.fr ? _frenchRules : _englishRules`. The classify parser merges groups with equal part of speech and transcription. The `enrich` pipeline runs `classify` then one `group` step per group, addressed by index. `words` is unique on (studied language, lemma).

## Goals / Non-Goals

**Goals:** one place per language for its rules; a choice step that reuses the existing pipeline.

**Non-Goals:** word forms (`add-word-details`), conjugation (`add-verb-conjugation`), changes to `PipelineWorker`.

## Decisions

**Language profiles.** `LanguageProfile` holds the classify rules, accent for transcriptions, accent label, and whether nouns have gender. `profileFor(Language)` is an exhaustive `switch`, so a new enum value fails to compile until handled. `ru` is not studiable and throws. Alternative: a map registry, rejected because a missing entry fails only at run time.

**Variants come from `classify`.** The response becomes `variants: [{lemma, hint, groups: [{partOfSpeech, transcription, gender?}]}]`, 1 to 4. One request either way. Groups are merged only within a variant.

**A `choose` step, not an engine change.** With one variant, `classify` continues as today. With several, it stores them and appends a `choose` step. Its handler sends nothing and returns `StepNeedsInput(StepError.ambiguous)`. On confirm, `WordQueue` writes the chosen groups, marks `choose` done, appends `group` steps, and sets the run to pending. Alternative: `StepNeedsInput` with a write, rejected because re-queuing would run `classify` again.

**Storage.** A new `variantsJson` column on `words` holds variants not on the card (all of them while waiting). `groupsJson` holds only chosen groups, so list preview, card, and handlers need no filtering. `WordGroup` gains optional `gender` and `hint`. Schema version 5 to 6.

**Groups are append-only.** Steps address groups by index, so adding a variant appends groups and steps and never reorders.

**Duplicates.** With one distinct lemma, the existing check runs after `classify`. With several, it runs at confirmation: saved lemmas are skipped; the first remaining lemma keeps the current word, each other gets a new word whose run starts at its `group` steps.

## Risks / Trade-offs

- [Model over-reports variants and asks too often] → Prompt states variants must differ in lemma, inflection, gender, or origin; test with "run", "record", "bank". Verify against the real model.
- [Model merges true homonyms] → Accepted; no local dictionary to check against.
- [Larger classify schema] → Limit of 4 variants.

## Migration Plan

The existing upgrade strategy recreates all tables. Data loss is accepted.
