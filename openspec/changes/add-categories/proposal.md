# Proposal

## Why

Saved words form one flat list, so the user cannot group them by topic or find a group again.

## What Changes

- The user creates categories that work like tags: a name and an optional emoji icon.
- A word can have any number of categories, assigned by hand from its card.
- The word list can be filtered by one or several categories.
- Categories can be renamed and deleted; deleting one keeps its words.

## Capabilities

### New Capabilities

- `word-categories`: creating and managing categories, assigning them to words, and filtering the word list.

### Modified Capabilities

None.

## Impact

Two new tables (schema version 4), a category repository, new screens under `lib/ui/categories/`, changes to the word list (now loaded in pages) and word card. No new dependencies. Apply after `generalize-pipeline`.

## Out of Scope

- Categories suggested by the model
- Sync to Google Drive
- Requiring all chosen categories at once, nesting, colours, manual ordering
- Showing categories in word list rows
