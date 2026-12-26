# Proposal

## Why

The word card shows every part-of-speech group and every sense in full, one after another. Finding one meaning of a word such as "run" takes a lot of scrolling.

## What Changes

- The card shows one part-of-speech group at a time; the user switches groups with tabs.
- Each sense is collapsed to its translations and first example sentence, neither truncated.
- A sense without translations shows its full meaning in their place.
- Tapping a sense expands it (meaning, grammar notes, all examples with translations); tapping again collapses it.
- A group with a single sense shows it expanded.
- A word with a single group shows its name without tabs.
- Each sense shows a chevron telling whether it can be expanded or collapsed.
- The transcription is more prominent and labelled "US", the accent the analysis already asks for.

## Out of Scope

- Remembering the chosen group, expanded senses or a preferred sense.
- Changes to prompts, stored data or re-analysis of saved words.
- The word list and its row preview.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `word-library`: the word details card shows one group at a time with collapsible senses.

## Impact

`lib/ui/word_details/widgets/` and `test/ui/word_details/`. No new dependencies, no data migration.
