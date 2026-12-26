# Tasks

Every task group ends with `flutter analyze` and `flutter test` passing and a commit with a short message.

## 1. Specs and storage

- [x] 1.1 Add `DetailsSpec` and declare English and French specs in the profiles; verify tests for which parts of speech have one
- [x] 1.2 Add `WordGroup.details`; verify JSON round-trip tests, including a group saved without details; commit

## 2. Step

- [x] 2.1 Build the prompt, schema, and parser from a `DetailsSpec`; verify tests for missing forms and unknown attribute values
- [x] 2.2 Add the `details` handler and append its steps after `group` steps, including after a choice and an added variant; verify pipeline tests for order, skipping, failure, and resume
- [x] 2.3 Remove irregular forms and countability from the sense grammar instruction; verify prompt tests; commit

## 3. Card

- [x] 3.1 Add labels for every key and value and a test that none is missing
- [x] 3.2 Add the details block above the meanings with waiting and failed states; verify widget tests for switching groups and a group without details; commit

## 4. Real model check

Run after section 5.

- [ ] 4.1 Fill "go", "advice", "can", "cheval", "beau", and "sortir" with a real key and record wrong or missing values in the change folder; commit

## 5. Form transcriptions and examples

- [x] 5.1 Ask for, parse, and store each form's transcription and examples; verify prompt, parser, round-trip, and pipeline tests, including details saved as bare text
- [x] 5.2 Switch the card between meanings and details, with the table followed by each form; verify widget tests; commit
