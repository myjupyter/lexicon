# Spec Delta

## MODIFIED Requirements

### Requirement: Typed answer in the sentence form
The user SHALL have three attempts to type the word, SHALL see how many are left, and SHALL be expected to use the form the sentence needs. Spelling SHALL be compared by the rules of the card exercise. A correct answer without help SHALL score 1 on the first attempt and 0.5 on a later one. A third wrong attempt SHALL show the answer and score 0. The right word in a wrong form SHALL NOT spend an attempt.

#### Scenario: Form of the sentence
- **WHEN** the gap needs "ran" and the user types "ran" on the first attempt
- **THEN** the card scores 1

#### Scenario: Right word, wrong form
- **WHEN** the gap needs "ran" and the user types "run"
- **THEN** the card asks to change the form, keeps the number of attempts, and scores nothing yet

#### Scenario: Missing accent
- **WHEN** the answer differs from a French word only in diacritics
- **THEN** it is accepted with 0.5 and the correct spelling is shown

#### Scenario: Out of attempts
- **WHEN** the third typed word is wrong
- **THEN** the word is shown in the sentence and the card scores 0
