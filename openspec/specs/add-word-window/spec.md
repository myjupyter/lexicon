# add-word-window Specification

## Purpose

The window in which the user adds words of the active language, typed one by one or picked from a text, without losing what was entered.

## Requirements

### Requirement: Window form
The system SHALL show the add-word window as a bottom sheet when the app window is narrower than 600px, and otherwise as a 560px wide dialog as tall as its content. Only the dialog SHALL have a close button. Both SHALL also close by a tap outside, and the sheet by a swipe down.

#### Scenario: Narrow window
- **WHEN** the window is opened in an app window 400px wide
- **THEN** it is a bottom sheet without a close button

#### Scenario: Wide window
- **WHEN** the window is opened in an app window 1200px wide
- **THEN** it is a 560px dialog with a close button

### Requirement: Steps in one window
The system SHALL show typing a word, entering a text and selecting words as steps of one window. A back button SHALL be shown only on word selection and SHALL return to the text. The system back action SHALL do the same there.

#### Scenario: Into From text
- **WHEN** the user taps "From text"
- **THEN** the same window shows the text input, without a back button

#### Scenario: Back to the text
- **WHEN** the user goes back from word selection
- **THEN** the entered text is shown again

### Requirement: Long content
The system SHALL keep the header and the bottom controls in place while long content scrolls between them, and the on-screen keyboard SHALL NOT cover the bottom controls.

#### Scenario: Long text
- **WHEN** a text of 1300 characters is shown for selection
- **THEN** the text scrolls and the title and "Save words" stay visible

### Requirement: Drafts
The system SHALL keep the typed word, the entered text and the word selection when the window closes, separately for each studied language, on this device, across app restarts. Reopening SHALL start on typing a word; "From text" SHALL resume the step left.

#### Scenario: Reopened after restart
- **WHEN** the user closes the window on word selection, restarts the app and opens "From text"
- **THEN** the same text, chips and unfinished expression are shown

#### Scenario: Another language
- **WHEN** the user switches the studied language and opens the window
- **THEN** the draft of the other language is not shown

### Requirement: Draft clearing
The system SHALL clear the typed word once it is accepted, and the text and selection once words are saved from them. A failed attempt SHALL keep the draft.

#### Scenario: Words saved
- **WHEN** the user saves words from a text and opens "From text" again
- **THEN** the text field is empty

#### Scenario: Input refused
- **WHEN** "Analyze" fails because the input is too long
- **THEN** the input stays in the field

### Requirement: Clearing the text
The system SHALL show a clear button in the text field while it is not empty. It SHALL remove at once the text, chips, unfinished expression and translation, and leave the typed word.

#### Scenario: Cleared
- **WHEN** the user taps the clear button and reopens the window
- **THEN** the text field is empty and nothing is selected

#### Scenario: Empty field
- **WHEN** the text field is empty
- **THEN** there is no clear button
