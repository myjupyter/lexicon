# Tasks

Every task group ends with `flutter analyze` and `flutter test` passing and a commit with a short message.

## 1. French request

- [x] 1.1 Add the French prompt, schema, and parser for the simple tenses; verify tests for missing persons and invalid shape
- [ ] 1.2 Send it for "aimer", "se souvenir", "haïr", and "falloir" with a real key and record whether one request is enough; commit

## 2. Tense builders

- [x] 2.1 Add `ConjugationBuilder` and the French builder; verify tests for avoir, être, either auxiliary, pronominal, and impersonal verbs
- [x] 2.2 Add the English builder; verify tests for a regular verb, an irregular verb, "be", and a modal; commit

## 3. Pipeline

- [x] 3.1 Add run `priority` and order by it; verify database and worker tests that a priority run goes next
- [x] 3.2 Add `WordGroup.conjugation`, the `conjugate` pipeline, and the queue action; verify tests for saving, retry, word deletion, and an unchanged word state; commit

## 4. Screen

- [x] 4.1 Add the "Conjugation" action on verb groups; verify widget tests that it is hidden for modal verbs and groups without details
- [x] 4.2 Add the conjugation screen with loading, error, and offline states; verify widget tests for both languages; commit
