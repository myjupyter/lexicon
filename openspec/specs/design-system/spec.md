# design-system Specification

## Purpose

Keeps common interface elements looking and behaving the same on every screen, in the light and dark themes.

## Requirements

### Requirement: Screen app bar
Every titled screen SHALL show its title centred, 20 logical pixels, extra bold, in an app bar 64 tall. The word list app bar, which holds the language switcher and search, is not a titled screen.

#### Scenario: Titled screen
- **WHEN** the user opens Settings, Practice, "My languages" or "Conjugation"
- **THEN** the title is centred in the same style and height

### Requirement: Back button
Every back button SHALL show the same chevron icon.

#### Scenario: Screen and search
- **WHEN** the user opens Settings, or search in a narrow window
- **THEN** the back button shows the same chevron as on the word card

### Requirement: Dialogs
Every dialog that asks for input or confirmation SHALL share one background, corner shape and extra bold title style. A confirmation that deletes something SHALL show its confirm action in the error color.

#### Scenario: Deletion
- **WHEN** the user asks to delete a word or a category
- **THEN** both dialogs look alike and "Delete" is in the error color

#### Scenario: Confirmation without deletion
- **WHEN** the user taps "I forgot this word"
- **THEN** the dialog looks the same and its confirm action is in the primary color

### Requirement: Selectable chips
Chips that can be selected SHALL have an 8 logical pixel radius and extra bold labels, filled with the primary color when selected and outlined when not.

#### Scenario: Same chip on different screens
- **WHEN** a category filter, an aspect group, a batch size or a reminder day is selected
- **THEN** each chip has the same shape, fill and label weight

### Requirement: Cards
Cards in the word list, on the practice screen and on the language selection screen SHALL be flat, with a 16 logical pixel radius and the same background as cards on the word card. A selected language card SHALL stay visibly marked.

#### Scenario: Word list and practice
- **WHEN** the user moves from the word list to the practice screen
- **THEN** both show flat cards with the same radius and background

### Requirement: Text fields
Outlined text fields SHALL have a 12 logical pixel radius. Search fields SHALL be filled and rounded, including model search.

#### Scenario: Input on different screens
- **WHEN** the user types an API key, a practice answer or a new word
- **THEN** each field has the same outline shape

#### Scenario: Model search
- **WHEN** the user opens the model picker
- **THEN** its search field looks like the category search field

### Requirement: Sheet or dialog
A secondary window SHALL open as a bottom sheet when the app window is narrower than 600 logical pixels and as a centred dialog otherwise, on every platform. Practice session screens are not secondary windows.

#### Scenario: Narrow desktop window
- **WHEN** the reminder settings open in a desktop window 500 pixels wide
- **THEN** they are a bottom sheet

#### Scenario: Wide tablet
- **WHEN** the model picker opens in a window 1000 pixels wide on a tablet
- **THEN** it is a dialog

### Requirement: Window buttons
Text and filled buttons at the bottom of a sheet or dialog window SHALL be at least 48 logical pixels tall with extra bold labels.

#### Scenario: Two windows
- **WHEN** the user opens the add-word window and the category window
- **THEN** their main buttons have the same height and label style

### Requirement: Empty states
An empty list or failed screen SHALL show a centred extra bold title, an optional muted explanation and its actions below.

#### Scenario: Nothing found
- **WHEN** a word search or a category search matches nothing
- **THEN** both show the message in the same style
