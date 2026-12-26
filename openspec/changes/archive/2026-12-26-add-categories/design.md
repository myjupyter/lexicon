# Design

## Context

The app has one main screen (the word list) with settings in its app bar. See proposal.md.

## Goals / Non-Goals

**Goals:** category writes go through one repository, where sync marking can be added later.

**Non-Goals:** category pipelines. These are local writes with nothing to run until sync exists.

## Decisions

### Data

```
categories       id, name, name_key (unique), icon?, created_at
word_categories  word_id (cascade), category_id (cascade), primary key both
```

`name_key` is lower-cased in Dart, because SQLite `lower()` does not handle Cyrillic. Ids are UUIDs. Categories are listed oldest first.

### Reading

`CategoryRepository` streams the categories and the assignments; blocs count in memory. `WordRepository` filters by category with an `IN` subquery, which does not multiply rows.

### Pagination

Keyset cursor on `(created_at, rowid)`, 30 words a page. `WordsBloc` finds the cursor that ends the next page and watches everything at least that new, so loaded words stay live. *Alternative:* a growing `LIMIT`, rejected because a cursor was asked for.

### Icon

A text field limited to one grapheme cluster, filled from the system emoji keyboard. *Alternative:* a picker package or a Material icon set; more code for the same result. Other single characters are not rejected.

### Navigation

No bottom bar. A filter button above the list opens a sheet with all words and a checkbox per category; the list shows words in any checked one. Checked categories appear as chips in a horizontally scrolling row beside the filter button. On the word card, the categories button comes before the assigned chips, in one horizontally scrolling row. Its "Edit" action opens the category screen (create, edit, delete). The word card has its own assignment sheet. Both sheets have an "Add" action in their header.

### Search

One search widget, shared by both sheets and the category screen, filters the loaded categories by name in memory. A magnifier button opens the field and closes it again, clearing the text.

## Risks / Trade-offs

- [A duplicate removed after analysis loses categories assigned meanwhile] → accepted; the window is short.
- [No emoji key on a desktop keyboard] → the system emoji picker works in the field.

## Migration Plan

Schema version 4 only creates the two tables.
