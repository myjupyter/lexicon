# Spec Delta

## ADDED Requirements

### Requirement: Centred word card
The system SHALL lay out the word card in a centred column 760 logical pixels wide, including 16 pixel side padding, in wider windows, and in the full width otherwise. The back and menu buttons SHALL stay at the window edges.

#### Scenario: Desktop window
- **WHEN** the card is shown in a window 1280 pixels wide
- **THEN** its content is 728 pixels wide and centred, and scrolling works over the side margins

#### Scenario: Phone window
- **WHEN** the card is shown in a window 390 pixels wide
- **THEN** its content fills the width and nothing is cut off

### Requirement: Categories on the card
The system SHALL show under the headword a button with a tag-and-plus icon that opens category selection, followed by a chip for each assigned category with its emoji when it has one.

#### Scenario: Assigned categories
- **WHEN** a word is in "home" and "kitchen"
- **THEN** the button is followed by both chips

#### Scenario: No categories
- **WHEN** a word has no category
- **THEN** only the button is shown

### Requirement: Headword while scrolled
The system SHALL show the headword centred in a tinted app bar while the large headword is scrolled out of view.

#### Scenario: Scrolled down and back
- **WHEN** the user scrolls past the headword and then back to the top
- **THEN** the headword appears in the app bar and then disappears

## MODIFIED Requirements

### Requirement: Delete a word
The system SHALL let the user delete a word from its details after confirmation. Delete SHALL be in a menu at the top right, and the confirmation SHALL name the word, say "The word will be removed with all its meanings." and mark the delete button as destructive.

#### Scenario: Confirmed delete
- **WHEN** the user taps delete and confirms
- **THEN** the word is removed and the user returns to the list without it

#### Scenario: Cancelled delete
- **WHEN** the user taps delete and cancels
- **THEN** the word stays saved

#### Scenario: Practised word
- **WHEN** the user opens the menu of a practised word
- **THEN** "I forgot this word" is offered above "Delete word"
