# Tasks

Every task group ends with `flutter analyze` and `flutter test` passing and a commit with a short message.

## 1. Safety net

- [x] 1.1 Add tests that record the system instructions and response schemas of the classification, details, and conjugation requests for English and French; verify they pass on the unchanged code; commit

## 2. Profiles

- [x] 2.1 Move each language's profile and conjugation builder into `lib/domain/models/languages/<code>/`; verify all tests pass unchanged; commit
- [x] 2.2 Add parts of speech, genders, endonym, and wrong-language message to the profile, and labels to attribute and form specs; verify UI tests pass and an unknown stored code is shown as is; commit

## 3. Templates

- [x] 3.1 Make the classification, details, and conjugation templates take a profile and build prompts, schemas, and parser checks from it; verify with a made-up profile that no English or French text remains and that the recorded English requests are unchanged; commit

## 4. French

- [x] 4.1 Drop phrasal verbs from French and add the preposition rule; verify tests that the schema omits them, the parser rejects one, and a word saved as one still opens; commit
- [ ] 4.2 Keep the preposition in compound tenses and ask for it in simple ones; verify builder tests for "penser à" and "se souvenir de"; commit

## 5. Real model check

- [ ] 5.1 Add "penser à", "se souvenir de", "avoir faim", and English "give up" with a real key, open their conjugations, and record the results in the change folder; commit
