# Tasks

## 1. Senses table

- [x] 1.1 Add the `senses` table and group and sense ids; split and join them in the word repository; verify repository tests cover reading, rewriting with kept ids and deletion; commit
- [x] 1.2 Replace `groupIndex` and `senseIndex` with `senseId` in text links, matching and the word screen; verify context, queue and word screen tests pass; commit

## 2. Pipelines

- [x] 2.1 Address groups by id in group, details and conjugate steps; verify queue tests, including adding a variant and choosing while a request runs; commit
- [x] 2.2 Keep marked and practised senses on refill; verify tests for a reworded, a missing and a dropped part of speech; commit
- [x] 2.3 Add the `mark` step to every enrichment path; verify tests for a typed word, a word from a text and a later text; commit

## 3. Progress per sense

- [ ] 3.1 Move progress to `senses` on the 0 to 10 scale and remove `word_progress`; verify scoring and repository tests give the same schedule as before; commit
- [ ] 3.2 Choose the asked sense in portion composition, one per word a day, and reset marked senses on "Forgot"; verify portion and practice tests; commit
- [ ] 3.3 Carry `senseId` through review and gap pipelines and history; verify review, card and gap session tests; commit

## 4. Word screens

- [ ] 4.1 Add the "Learn" / "Learning" button and the counter per part of speech, keeping at least one sense of the word marked; verify widget tests; commit
- [ ] 4.2 Add the score ring to senses, the word header and the word list in both themes; verify widget tests for each colour band, rounding and no ring; commit
- [ ] 4.3 Store `filledBy` and show the source line; verify repository and widget tests for a filled, refilled and unfilled word; commit
- [ ] 4.4 Update `docs/arch/`; verify the diagrams match the tables and pipeline steps; commit

## 5. Integration

- [ ] 5.1 Run `flutter analyze` and `flutter test`, then add a word, change its mark and practise it on the simulator, comparing the screens with the designs
