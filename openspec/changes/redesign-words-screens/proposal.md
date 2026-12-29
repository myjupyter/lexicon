# Proposal

## Why

The words and categories screens no longer match the approved design: search and filtering take extra taps, category management is split across a sheet and a separate screen, and emoji must be typed by hand.

## What Changes

- Search: on narrow windows the magnifier replaces the app bar with a search field; on wide windows the field is always in the app bar. Matches are highlighted in yellow.
- Chips above the list: "All" and the categories applied in the window, switched on and off without removing them; "Clear" in the window removes them.
- One category window for choosing, searching, creating, editing and deleting, used both to filter the list and to assign categories to a word. It is a bottom sheet below 600 logical pixels and a dialog from 600.
- Filtering from the window applies only on "Show words"; closing it discards the selection.
- The separate Categories screen is removed.
- Emoji is optional: offline RU/EN suggestions by name, the full emoji set with search, or no emoji. A manual choice is never overwritten by suggestions.
- New empty states, with an illustration when there are no words.
- Word cards in one column or a grid, keeping their current content.
- The add button becomes circular and stays bottom right.
- Outline and error colours from the design apply to the whole app.

## Capabilities

### New Capabilities

- `category-emoji`: suggesting, choosing and omitting the emoji of a category.

### Modified Capabilities

- `word-categories`: chips, the single category window, deferred filtering, category search and deletion.
- `word-search`: search control per window width, match highlighting, nothing-found message.
- `word-library`: card layout, empty states, add button.
- `studied-languages`: language switcher in the word list header.

## Impact

- `lib/ui/words`, `lib/ui/categories`, `lib/ui/word_details`, `lib/ui/core`.
- New emoji catalogue service and suggestion use case.
- New dependency: `emoji_picker_flutter` (data only).
- New assets: empty-state illustration (light and dark).
- No database schema change; existing category icons are kept.
- Widget tests for the words screen, search, filter and categories are rewritten.

## Out of Scope

- What a word card shows, the word details screen beyond its category window, adding words, practice and settings.
- Which other windows are sheets or dialogs.
- Skin tones, reordering categories, French emoji names.
- Changes to what search matches.
