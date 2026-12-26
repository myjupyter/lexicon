# Proposal

## Why

What is specific to a studied language is spread over the profile, the prompt templates, and UI label files, so adding or adjusting a language means finding every place. French is offered parts of speech it does not have: "penser à" became a phrasal verb with no conjugation.

## What Changes

- Each studied language gets one developer-written profile, the single place that says what the language has: parts of speech and their rules for the model, noun genders, attributes and forms with their labels, pronunciation, prompt examples, conjugation, names, and messages.
- Prompt templates become language-independent. Prompts and response schemas are filled from the profile.
- French no longer offers phrasal verbs. A verb with its preposition is a verb and keeps the preposition in compound tenses.
- English requests and screens stay as they are.

## Capabilities

### New Capabilities

- `language-profiles`: what each studied language has, and that analysis and screens follow it.

### Modified Capabilities

- `verb-conjugation`: French verbs given with a preposition keep it in every tense.

## Impact

`LanguageProfile` and its helpers, the classification, details, and conjugation prompts, the French conjugation builder, and UI label files. No database change.

Words already saved as French phrasal verbs stay as they are; delete and add them again to get conjugation.

## Out of Scope

- Settings for users: profiles are changed in code.
- Checking that separate model answers agree with each other (a later change).
- Adding a third studied language.
- New tenses or constructions, such as the futur proche.
- Translating the interface.
