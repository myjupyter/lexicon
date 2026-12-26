# Tasks

Run `flutter analyze` and `flutter test` before each commit.

## 1. Collapsible senses

- [x] 1.1 Make `SenseCard` expandable (collapsed: translations or meaning, first example; expanded: the rest; single sense starts expanded); verify with widget tests for expand, collapse, no translations and single sense, updating existing ones
- [x] 1.2 Commit: `feat: collapse word senses`

## 2. Part-of-speech tabs

- [x] 2.1 Show one group at a time with tabs, a plain label for a single group, transcription in duplicate tab labels, and state text for unfinished groups; verify with widget tests for switching, duplicates, single group and unfinished group
- [x] 2.2 Keep expansion across tab switches and reset it on reopening; verify with a widget test for both, including a live update from enrichment
- [x] 2.3 Commit: `feat: switch parts of speech with tabs`
