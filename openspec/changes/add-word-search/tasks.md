# Tasks

## 1. Search key and storage

- [x] 1.1 Add the folding and search-key functions in `lib/utils/search_key.dart`; verify with unit tests covering accents, `ё`, `й`, ligatures, apostrophes and value boundaries
- [x] 1.2 Add the `searchKey` column, fill it when the repository writes a word, bump the schema to 11 and backfill saved words; regenerate drift code and verify with a test that upgrades a version 10 database and finds a word by translation
- [x] 1.3 Run `flutter analyze` and `flutter test`, then commit: `feat: store a search key for words`

## 2. Queries and state

- [x] 2.1 Add the query to `findPageEnd`, `watchNewestFirst` and a matching-count stream, and update the fakes; verify with repository tests for translation match, category combination and paging
- [x] 2.2 Add `WordsSearchChanged`, `WordsViewReset`, the query in `WordsLoaded` and count-based `hasMore`; verify with bloc tests that reset clears both and `All words` keeps the search
- [x] 2.3 Run `flutter analyze` and `flutter test`, then commit: `feat: search words in the list`

## 3. Words screen

- [x] 3.1 Move the filter to an app bar icon and show chips only when categories are chosen; update `category_filter_test.dart` and `language_drawer_test.dart` and verify they pass
- [x] 3.2 Add the search icon and collapsible field, the `No matching words` state and reset after adding a word; verify with widget tests for open, collapse, clear, keep-with-text and language switch
- [x] 3.3 Run `flutter analyze` and `flutter test`, check the screen on a device with light and dark themes, then commit: `feat: add search and filter icons to the words screen`
