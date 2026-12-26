# Design

## Context

`LanguageProfile` already holds prompt examples, accent, noun gender, details specs, and the conjugation builder. Outside it: the part-of-speech enum is offered whole to every language; `ClassifyPrompt` names phrasal verbs; `ConjugationPrompt` contains French rules; attribute, form, language name, and wrong-language texts live in `lib/ui/core`. Persisted words store part-of-speech, gender, attribute, and form codes.

## Goals / Non-Goals

**Goals:** one folder per language; templates with no language-specific text; a missing profile field is a compile error.

**Non-Goals:** profiles as data files; changing stored data; changing what English sends.

## Decisions

**Typed Dart, one folder per language** (`lib/domain/models/languages/<code>/`): `profile.dart` and, where needed, `conjugation.dart`. Alternative: JSON or YAML assets, rejected because errors would surface at run time and conjugation stays code either way.

**Profile lists, enums stay global.** `PartOfSpeech` and `Gender` remain the set of all codes; each profile lists its subset with a model rule where needed. Stored words keep parsing. Alternative: per-language enums, rejected as needing a data migration.

**Schema enforces, parser checks.** The response schema's enums come from the profile, and the parser rejects values outside it. A prompt sentence alone would not be reliable.

**Labels move into the specs.** `AttributeSpec` and `FormSpec` carry their labels; language endonym and wrong-language message move to the profile. An unknown stored code is shown as is. Flags stay an exhaustive switch in the UI, since painting is not domain data.

**Prompts take a profile.** Templates receive a `LanguageProfile` instead of looking one up, so a test with a made-up profile shows that no language text is built in. Conjugation rules come from the profile's builder.

**French prepositions.** The builder treats the words after the infinitive (after "se" if pronominal) as a complement, removes it from the saved participle if present, and appends it to compound forms. Its IPA is the tail of the lemma transcription, or none when that cannot be split. A local untested draft exists in `git stash` ("french verb with preposition").

**Safety net.** Before refactoring, tests record the current English and French prompts and schemas. English must stay identical; French may differ only as this change intends.

## Risks / Trade-offs

- [The model may still label "penser à" as an expression] → A rule in the French profile, and a check with a real key.
- [Complements such as "faim" in "avoir faim" are treated like prepositions] → Word order is the same, so the compound form is correct.
- [Participle agreement with a complement stays approximate] → Accepted, as today.
