# Spec Delta

## MODIFIED Requirements

### Requirement: Texts on the word card
The system SHALL show on a word's card every text the word was saved from, whole and newest first, with the selected words highlighted and the translation when there is one. The translation SHALL be under its text, styled like the translation of an example sentence.

#### Scenario: One text
- **WHEN** the user opens a word saved from a text of three sentences
- **THEN** all three are shown with the word highlighted

#### Scenario: Several texts
- **WHEN** a word was saved from two texts
- **THEN** both texts are shown

#### Scenario: Typed word
- **WHEN** the word was added without a text
- **THEN** no text section is shown

#### Scenario: Translated text
- **WHEN** a saved text has a translation
- **THEN** it is shown under the text in the same style as example translations

#### Scenario: Text without a translation
- **WHEN** a saved text has no translation
- **THEN** only the text is shown

#### Scenario: Highlight that wraps
- **WHEN** the selected words do not fit on one line
- **THEN** they wrap and stay highlighted on both lines
