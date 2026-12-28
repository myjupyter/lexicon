# Design

## Context

The list is paged by a keyset cursor in `WordRepository`, so search must run in the database. Translations live inside `groupsJson`. SQLite `lower()` handles ASCII only, which is why `lemmaKey` and `enteredKey` are prepared in Dart. `WordsBloc` derives `hasMore` from the total count and category assignments, which cannot account for a text query.

## Goals / Non-Goals

**Goals:** search that works with paging and the category filter; one definition of text folding used for writing, migrating and querying.

**Non-Goals:** full-text index, debouncing (queries are local and the library is small).

## Decisions

**A `searchKey` column on `words`.** It holds the folded lemma, entered form and translations joined with `\n`, so a query cannot match across two values. It is built wherever the repository builds a row, so every insert and update keeps it current. Alternatives: `LIKE` on `groupsJson` also matches meanings and examples; filtering in memory breaks paging; FTS5 adds a virtual table and triggers for little gain.

**Folding in `lib/utils/search_key.dart`.** Lowercase, unify apostrophes, map precomposed Latin letters with diacritics, `ё`, `œ`, `æ`, and drop combining grave, acute, circumflex, diaeresis and cedilla. The combining breve is kept so `й` stays distinct. An explicit table avoids a new dependency. `lookupKey` is unchanged, so duplicate detection keeps accents.

**Match with `instr(searchKey, query) > 0`.** Unlike `LIKE`, `%` and `_` need no escaping.

**Count matches in the database.** The repository gets a count stream taking the same categories and query as the page query. `hasMore` compares it with the loaded length. `totalCount` stays unfiltered for the filter sheet. This replaces the assignment-based calculation.

**Separate reset event.** `WordsFilterCleared` is also the filter sheet's `All words` and must keep the search. A new `WordsViewReset` clears both and is sent after adding a word. `WordsSearchChanged` restarts from the first page; the existing generation counter drops stale results.

**UI.** Two `AppBar` actions. Whether the field is open is widget state; the query is in `WordsLoaded`, and the field follows it when the bloc resets it. The field unfocuses on a tap outside, which triggers the collapse when empty. Tapping the search icon while the field holds text focuses it. The field's state is keyed by language.

## Risks / Trade-offs

- [`instr` scans every row] → acceptable for a personal library.
- [Folding table misses a letter] → English and French are covered; extend the table with new languages.
- [A change to folding leaves old keys stale] → it needs a migration that rebuilds `searchKey`.

## Migration Plan

Schema 11 adds `searchKey` with an empty default, then fills it for every word from `lemma`, `enteredWord` and `groupsJson`, reading only those columns. Versions below 7 are still recreated. There is no downgrade path.
