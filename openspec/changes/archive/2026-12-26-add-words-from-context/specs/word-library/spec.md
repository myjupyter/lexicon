# Spec Delta

## MODIFIED Requirements

### Requirement: Duplicate prevention
The system SHALL NOT keep a second word with the same lemma (case-insensitive) in the same studied language. When the input matches a saved word of that language it SHALL open that word; when an analysed lemma matches one, it SHALL remove the new word and tell the user. A text belonging to a word that is not kept SHALL move to the saved word.

#### Scenario: Same word entered again
- **WHEN** "Run" is saved and the user submits "run"
- **THEN** no request is sent and the existing "run" card opens with a notice

#### Scenario: Inflected form of saved word
- **WHEN** "run" is saved and the user submits "ran"
- **THEN** after the check the new "ran" word is removed and a notice says "run" is already saved

#### Scenario: Same spelling in another language
- **WHEN** "pain" is saved in English and the user adds "pain" in French
- **THEN** a French "pain" is saved and both are kept

#### Scenario: Accented capitals
- **WHEN** "école" is saved and the user submits "École"
- **THEN** the existing card opens

#### Scenario: Saved word selected in a text
- **WHEN** "run" is saved and the user selects "run" in a text and saves
- **THEN** no second word is created and the text is added to the "run" card

#### Scenario: Inflected form selected in a text
- **WHEN** "run" is saved and the user selects "ran" in a text and saves
- **THEN** after the check the new word is removed and the text is added to the "run" card
