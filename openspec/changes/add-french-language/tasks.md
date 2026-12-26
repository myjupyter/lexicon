# Tasks

Read `docs/arch_guide.md` first. Each group ends with `flutter analyze` and `flutter test` passing and a short commit. `compact-word-card` must be archived before this change is archived.

## 1. Language selection storage

- [x] 1.1 Add `Language.fr`, the studiable set, and `LanguageRepository` (selected, active, stream); verify with repository tests for defaults, persistence, and hiding the active language
- [x] 1.2 Commit

## 2. Separate word and category pools

- [x] 2.1 Recreate the schema as version 5 with the new keys, `language`, `enteredKey`, and `lane` columns; verify with an upgrade test from version 4
- [x] 2.2 Scope word queries, duplicate checks, counts, and paging by language; verify tests for the same spelling in two languages and for "École"
- [x] 2.3 Scope category creation, listing, and assignment by language; verify repository tests for equal names in two languages
- [x] 2.4 Make `WordQueue.add` use the active language and set the run lane; verify queue tests
- [x] 2.5 Commit

## 3. Holding hidden languages

- [x] 3.1 Make the store and worker skip held lanes; verify worker and repository tests for hidden words, hiding during a step, and keeping delays
- [x] 3.2 Wake the queue when a language is added back; verify with a queue test
- [x] 3.3 Commit

## 4. Language selection screen

- [x] 4.1 Build the card grid with flags and endonyms and show it while nothing is selected; verify widget tests for disabled Continue, multi-selection, and restart
- [x] 4.2 Commit

## 5. Drawer and per-language screens

- [ ] 5.1 Add the drawer (languages, "Manage languages", "Settings"), the title, and the keyed `WordsBloc`; remove the gear icon; verify widget tests for switching and filter reset
- [ ] 5.2 Show the target language in the add sheet and pass the language to category screens and sheets; verify widget tests
- [ ] 5.3 Remove the studied language row from Settings; verify settings tests
- [ ] 5.4 Commit

## 6. French analysis

- [ ] 6.1 Add French transcription, accent, and elision rules to the classification prompt; verify prompt tests for both languages
- [ ] 6.2 Show the `US` or `FR` badge and name the language in the wrong-language message; verify widget tests
- [ ] 6.3 Commit

## 7. Integration check

- [ ] 7.1 Run the app with a real key and add "école", "ecole", "l'école", "pain" in both languages, and "through" in French; verify the results match the specs
