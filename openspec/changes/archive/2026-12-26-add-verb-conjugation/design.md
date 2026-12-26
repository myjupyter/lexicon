# Design

## Context

Builds on details from `add-word-details` (verb type, auxiliary, participles, pronominal). `PipelineWorker` accepts several pipeline definitions. Runs are unique per subject and type and are taken oldest first. The word's state comes only from its `enrich` run.

## Goals / Non-Goals

**Goals:** all tenses in one request at most; conjugation failures isolated from the word.

**Non-Goals:** parallel requests; checking linguistic correctness.

## Decisions

**Separate `conjugate` pipeline.** One run per word, one step per verb group (argument: group index). Alternative: steps in `enrich`, rejected because a failure would mark the word failed.

**Priority.** `pipeline_runs` gains `priority`; the next run is chosen by priority, then age. A running request is not interrupted. Alternative: backdating `createdAt`, rejected as misleading. Schema version bumps, recreating the database.

**Tense builders.** The profile provides an optional `ConjugationBuilder`: it declares the tables to request (possibly none) and builds the full list of tenses from them and the group's details. This is code, not data, so a language with compound tenses needs its own builder.

- French requests présent, imparfait, passé simple, futur simple, conditionnel présent, subjonctif présent and imparfait, impératif. The model includes subject and reflexive pronouns, which covers elision and aspirated h. The builder makes compound tenses from fixed avoir and être tables plus the participle.
- English requests nothing. It builds from the lemma and saved forms, with a fixed table for "be".

**Transcriptions.** The French request returns IPA for each cell. Compound tenses combine fixed auxiliary IPA with the saved participle IPA, applying elision and pronoun liaison. English combines fixed IPA for pronouns and auxiliaries with the saved forms. Subject pronouns move to the first column unless elided.

**Storage.** Only fetched tables are saved, as `WordGroup.conjugation` (`{tense: [{text, transcription}]}`) in `groupsJson`. Built tenses are computed on display.

**Screen.** A separate screen has a tab per mood (French) or time (English). Each tab shows one table with persons as rows and related tenses as columns, such as a simple tense and its compound; chips switch the table when a tab has more than one.

## Risks / Trade-offs

- [Agreement rules have exceptions, notably pronominal verbs such as "se parler"] → Show "(e)(s)" and accept; revisit if it misleads.
- [About 45 cells may exceed schema or output limits] → Check with a real key before building the UI; split into two steps if needed.
- [Wrong forms from the model] → Accepted.
