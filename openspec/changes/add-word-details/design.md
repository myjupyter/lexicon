# Design

## Context

Builds on `LanguageProfile` from `add-language-profiles-and-variants`. Enrichment runs one `group` step per group. Requests run one at a time and are rate limited.

## Goals / Non-Goals

**Goals:** a new language declares its details as data, with no new handler, parser, or widget.

**Non-Goals:** tables such as conjugation; backfilling saved words.

## Decisions

**Declarative spec.** `profile.detailsFor(partOfSpeech)` returns null or a `DetailsSpec`: attributes (key, allowed values) and forms (key, instruction for the model). The JSON schema, prompt, and parser are derived from it. Alternative: typed classes such as `FrenchNoun`, rejected because each language would need models, parsing, and UI.

**Generic storage.** `WordGroup.details` is `{attributes: {key: value}, forms: {key: {text, transcription, examples}}}` inside `groupsJson`. A form saved as bare text is read without transcription or examples. Keys are stable codes; English labels live in `ui/core`. A test checks every declared key and value has a label. Gender stays on the group and is not collected again.

**One step per group, not per field.** A `details` step (argument: group index) is appended after all `group` steps, only for groups with a spec. A step is one request. Alternative: merge into the `group` request, rejected to keep meanings independent of details and the schemas small.

**Contents.**

| Language, part of speech | Attributes | Forms |
| --- | --- | --- |
| en verb | type: regular, irregular, modal; transitivity: transitive, intransitive, both | past, past participle, third person, -ing |
| en noun | countability: countable, uncountable, both | plural, counterpart |
| en adjective | none | comparative, superlative |
| fr verb | group: first, second, third; auxiliary: avoir, être, both; pronominal: yes, no | past participle, present participle |
| fr noun | none | plural, counterpart |
| fr adjective | none | masculine and feminine, singular and plural |

Multiple accepted forms share one string ("burned / burnt").

**Forms carry examples.** The `details` request also returns each form's transcription and 2 or 3 examples, translated when the native language differs. Attributes get none. Alternative: a second request on first opening, rejected because the details would not be available offline.

**Switch, not tabs.** A segmented button switches the selected group between translations (called meanings when there are none to give) and details, so it does not read as a second row of part-of-speech tabs.

**Choice and added variants** append `details` steps the same way. When a variant is added, unfinished `details` steps are closed and appended again after the new `group` steps, so meanings always come first. A running one is left in place.

**Pending marker.** A group whose `details` step is queued is saved with `expectsDetails`. The card sees only the run, so without it a group saved before details existed would look like one still waiting.

## Risks / Trade-offs

- [More requests per word, up to 13 for 6 groups] → Only three parts of speech get details; rate limits already wait and resume.
- [A failed details step blocks later ones] → They run after all meanings.
- [Wrong forms from the model] → Accepted.
