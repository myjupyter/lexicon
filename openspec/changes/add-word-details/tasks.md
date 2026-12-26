# Tasks

Every task group ends with `flutter analyze` and `flutter test` passing and a commit with a short message.

## 1. Specs and storage

- [ ] 1.1 Add `DetailsSpec` and declare English and French specs in the profiles; verify tests for which parts of speech have one
- [ ] 1.2 Add `WordGroup.details`; verify JSON round-trip tests, including a group saved without details; commit

## 2. Step

- [ ] 2.1 Build the prompt, schema, and parser from a `DetailsSpec`; verify tests for missing forms and unknown attribute values
- [ ] 2.2 Add the `details` handler and append its steps after `group` steps, including after a choice and an added variant; verify pipeline tests for order, skipping, failure, and resume
- [ ] 2.3 Remove irregular forms and countability from the sense grammar instruction; verify prompt tests; commit

## 3. Card

- [ ] 3.1 Add labels for every key and value and a test that none is missing
- [ ] 3.2 Add the details block above the meanings with waiting and failed states; verify widget tests for switching groups and a group without details; commit

## 4. Real model check

- [ ] 4.1 Fill "go", "advice", "can", "cheval", "beau", and "sortir" with a real key and record wrong or missing values in the change folder; commit
