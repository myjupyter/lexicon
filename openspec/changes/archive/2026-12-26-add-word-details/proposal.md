# Proposal

## Why

A card gives meanings but not how the word changes: irregular past forms, plurals, gender pairs, French agreement. These are buried in free-text grammar notes, if present at all.

## What Changes

- Each language profile declares, per part of speech, which attributes and forms to collect.
- A new step after the meanings fills them for each group, using one generic handler, prompt, and parser.
- English: verbs (type, transitivity, past, past participle, third person, -ing), nouns (countability, plural, gender counterpart), adjectives (comparative, superlative).
- French: verbs (group, auxiliary, pronominal, participles), nouns (plural, gender counterpart), adjectives (masculine and feminine, singular and plural).
- Each form comes with its transcription and example sentences.
- The card switches between the meanings and the details; the details show a table of attributes and forms, then each form with its transcription and examples.
- Sense grammar notes stop repeating irregular forms and countability.

## Capabilities

### New Capabilities

- `word-grammar`: grammar attributes and forms collected and shown per language and part of speech.

### Modified Capabilities

None.

## Impact

Language profiles, a new enrichment step and parser, `WordGroup` (stored in `groupsJson`, no schema change), word details screen.

## Out of Scope

- Conjugation tables (`add-verb-conjugation`).
- Filling details for words saved before this change.
- Phrasal verbs, expressions, and other parts of speech.
- Checking that the model's forms are linguistically correct.

## Depends On

`add-language-profiles-and-variants`.
