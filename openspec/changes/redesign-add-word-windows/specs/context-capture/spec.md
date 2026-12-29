# Spec Delta

## MODIFIED Requirements

### Requirement: Entry from the add button
The system SHALL show a "From text" action while the add button is long-pressed, and SHALL open the add-word window on its text step when the finger is released over it. A tap on the add button SHALL keep opening the add-word window, which SHALL also offer "From text".

#### Scenario: Slide and release
- **WHEN** the user long-presses the add button, slides onto "From text" and releases
- **THEN** the window opens on its "From text" step

#### Scenario: Released elsewhere
- **WHEN** the user releases outside "From text"
- **THEN** the action disappears and nothing opens

#### Scenario: Without the gesture
- **WHEN** the user taps the add button and then "From text" in the window
- **THEN** the window shows the "From text" step

### Requirement: Word selection
The system SHALL collect tapped words of the confirmed text, adjacent or not, into one new expression of up to 60 characters, and SHALL make it a selected item on "Done". Tapping a collected word SHALL remove it. The new expression SHALL be clearable as a whole, and each item removable.

#### Scenario: Two separate words
- **WHEN** the user taps a word, "Done", another word and "Done"
- **THEN** two items are selected

#### Scenario: Separated expression
- **WHEN** the user taps "gave" and "up" in "He gave it up" and then "Done"
- **THEN** one item "gave up" is selected

#### Scenario: Unselect
- **WHEN** the user removes a selected item
- **THEN** its words are no longer marked

#### Scenario: Word of an item
- **WHEN** the user taps "up" while "gave up" is an item
- **THEN** "up" moves into the new expression and the item "gave" remains

#### Scenario: Too long
- **WHEN** a tap would make the expression longer than 60 characters
- **THEN** the word is not added and the user is told the limit

### Requirement: Saving the selection
The system SHALL save the text, its translation and one word per selected item when the user confirms the selection, without waiting for any request. The confirm action SHALL show the number of items, and an unfinished expression SHALL NOT be saved. Closing without saving SHALL add nothing to the dictionary.

#### Scenario: Save
- **WHEN** the user selects two new words and saves
- **THEN** the window closes and both are listed as waiting

#### Scenario: Offline
- **WHEN** the device is offline and the user saves
- **THEN** the words are saved and the translation is filled in later without user action

#### Scenario: Nothing selected
- **WHEN** there is no selected item, even with an unfinished expression
- **THEN** saving is unavailable

#### Scenario: Only reading
- **WHEN** the user reads the translation and closes the window
- **THEN** neither the text nor any word is added to the dictionary

#### Scenario: Unfinished expression
- **WHEN** the user saves one item while another expression is unfinished
- **THEN** only the item is saved

## ADDED Requirements

### Requirement: Selection follows its text
The system SHALL keep the selection and translation while the confirmed text is unchanged, and SHALL discard them when a different text is confirmed.

#### Scenario: Unchanged
- **WHEN** the user goes back and continues with the same text
- **THEN** the items and translation are shown without a new request

#### Scenario: Changed
- **WHEN** the user goes back, edits the text and continues
- **THEN** nothing is selected and the new text is translated
