# context-capture Specification

## Purpose

Lets the user add unknown words straight from a text they are reading, and keeps the texts those words were met in as their examples.

## Requirements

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

### Requirement: Text input
The system SHALL accept a pasted or typed text of the active language of up to 2000 characters and SHALL send no request before the user confirms it.

#### Scenario: Too long
- **WHEN** the text has 2001 characters
- **THEN** it cannot be confirmed and the user is told the limit

#### Scenario: Empty
- **WHEN** the text is blank
- **THEN** it cannot be confirmed

### Requirement: Text translation
When the native language differs from the studied one, the system SHALL translate the confirmed text into the native language and show the translation on the text screen.

#### Scenario: Translation shown
- **WHEN** the user confirms an English text with Russian as the native language
- **THEN** its Russian translation appears on the same screen

#### Scenario: Same language
- **WHEN** the native and studied languages are the same
- **THEN** no translation is requested or shown

#### Scenario: Translation fails
- **WHEN** the translation cannot be received
- **THEN** the reason is shown with a Retry action and words can still be selected and saved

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

### Requirement: Selection follows its text
The system SHALL keep the selection and translation while the confirmed text is unchanged, and SHALL discard them when a different text is confirmed.

#### Scenario: Unchanged
- **WHEN** the user goes back and continues with the same text
- **THEN** the items and translation are shown without a new request

#### Scenario: Changed
- **WHEN** the user goes back, edits the text and continues
- **THEN** nothing is selected and the new text is translated

### Requirement: Texts on the word card
The system SHALL show on a word's card every text the word was saved from, whole and newest first, with the selected words highlighted and the translation when there is one.

#### Scenario: One text
- **WHEN** the user opens a word saved from a text of three sentences
- **THEN** all three are shown with the word highlighted

#### Scenario: Several texts
- **WHEN** a word was saved from two texts
- **THEN** both texts are shown

#### Scenario: Typed word
- **WHEN** the word was added without a text
- **THEN** no text section is shown

### Requirement: Sense used in the text
The system SHALL mark the sense used in each saved text once the word's senses are filled.

#### Scenario: Matching sense
- **WHEN** "run" is saved from "She runs a small shop"
- **THEN** the sense about managing is marked as met in the text

#### Scenario: No matching sense
- **WHEN** none of the senses fits the text
- **THEN** no sense is marked and the text is still shown

### Requirement: Texts follow their words
The system SHALL delete a saved text once no saved word refers to it.

#### Scenario: Last word deleted
- **WHEN** the user deletes the only word saved from a text
- **THEN** the text and its translation are removed

#### Scenario: Other words remain
- **WHEN** one of two words saved from a text is deleted
- **THEN** the other keeps its text

### Requirement: Saved data survives the upgrade
The system SHALL keep saved words and categories when the app is updated to support texts.

#### Scenario: Update
- **WHEN** a user with saved words installs the new version
- **THEN** the words and their categories are still there
