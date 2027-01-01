# Spec Delta

## MODIFIED Requirements

### Requirement: Typed answer
The user SHALL have three attempts to type the word, and SHALL see how many are left. Case, surrounding spaces and apostrophe style SHALL be ignored. A correct answer without help SHALL score 1 on the first attempt and 0.5 on a later one. A third wrong attempt SHALL show the answer and score 0.

#### Scenario: Typo
- **WHEN** the first typed word is wrong
- **THEN** the card says so, keeps the input, shows two attempts left, and scores nothing yet

#### Scenario: Second attempt
- **WHEN** the second typed word is right
- **THEN** the card scores 0.5

#### Scenario: Out of attempts
- **WHEN** the third typed word is wrong
- **THEN** the answer is shown and the card scores 0
