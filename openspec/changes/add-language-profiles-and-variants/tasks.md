# Tasks

Every task group ends with `flutter analyze` and `flutter test` passing and a commit with a short message.

## 1. Language profiles

- [x] 1.1 Add `LanguageProfile` and `profileFor`, move classify rules and accent label into profiles; verify existing prompt tests pass unchanged; commit

## 2. Variants in the word check

- [ ] 2.1 Add `gender` and `hint` to `WordGroup` and a `WordVariant` model; verify JSON round-trip tests
- [ ] 2.2 Add `variantsJson` to `words`, bump schema to 6; verify database tests for storing variants and upgrading from 5
- [ ] 2.3 Change the classify prompt, schema, and parser to variants with French noun gender; verify parser tests for one variant, several, over the limit, and invalid gender; commit

## 3. Choice step

- [ ] 3.1 Add the `choose` step and `StepError.ambiguous` with its state text; verify pipeline tests: several variants wait, next word runs, restart sends no new check
- [ ] 3.2 Add confirmation to `WordQueue` for one and several lemmas, including saved duplicates; verify word queue tests for each spec scenario; commit

## 4. Card

- [ ] 4.1 Add the variant selection list (Material 3 checkbox tiles and a filled button) to the card; verify widget tests for selecting, confirming, and the disabled button
- [ ] 4.2 Tell tabs apart by gender or hint and show gender on noun groups; verify widget tests; commit

## 5. Add a variant later

- [ ] 5.1 Offer unselected same-lemma variants on the card and append groups and steps; verify tests that filled groups are unchanged, including while a request is running
- [ ] 5.2 Check "lie", "tour", "suis", "run", and "record" with a real key and record the results in the change folder; commit
