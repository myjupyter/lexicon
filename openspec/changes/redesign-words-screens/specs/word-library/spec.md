# Spec Delta

## ADDED Requirements

### Requirement: Word cards
The system SHALL show each word of the list as a rounded card, in one column in a window narrower than 600 logical pixels and otherwise in as many equal columns as fit, ordered left to right and top to bottom, newest first.

#### Scenario: Narrow window
- **WHEN** the list is shown in a window 390 pixels wide
- **THEN** there is one column

#### Scenario: Desktop window
- **WHEN** the list is shown in a window 1280 pixels wide
- **THEN** there are four columns

#### Scenario: Pages
- **WHEN** the user scrolls to the end of the grid and older words exist
- **THEN** they are appended

### Requirement: Empty states
Without a search, an empty list SHALL show an illustration matching the theme with a title and a line below it. With no category chosen: "No words yet", "Add your first word to start." With categories chosen: "Choose another category or show all." and "Show all words" under "No words yet in the category", or "No words yet in these categories" for several, When "Every tag" is chosen and no word has all of the two or more categories that are on, it SHALL show "No words with every tag", a line naming them, and "Show words with any tag".

#### Scenario: Empty library
- **WHEN** the active language has no words
- **THEN** the illustration, "No words yet" and its line are shown, even if a category is chosen

#### Scenario: Empty category
- **WHEN** the one chosen category has no words and the library has some
- **THEN** the illustration and "No words yet in the category" are shown

#### Scenario: Show all words
- **WHEN** the user taps "Show all words"
- **THEN** the choice is cleared and all words are listed

#### Scenario: Little height
- **WHEN** the illustration and text do not fit the height
- **THEN** they can be scrolled

### Requirement: Circular add button
The system SHALL show the add button as a circle in the bottom right corner on every platform, keeping what a tap and a long press do.

#### Scenario: Shape
- **WHEN** the words screen is shown
- **THEN** the add button is circular at the bottom right

## MODIFIED Requirements

### Requirement: Word list
The system SHALL list the saved words of the active language newest first. Each card SHALL show the lemma (the entered word until known), the first group's transcription, a short preview from the first senses, and a mark when the word is not finished.

#### Scenario: Ordering
- **WHEN** the user saved "run" and then "receive"
- **THEN** "receive" comes before "run"

#### Scenario: Only the active language
- **WHEN** words are saved in both languages and French is active
- **THEN** only French words are listed

#### Scenario: Preview without translations
- **WHEN** a word was saved with English as the native language
- **THEN** its card previews the beginning of its first meaning

#### Scenario: Empty library
- **WHEN** no words are saved in the active language
- **THEN** the empty state "No words yet" is shown

#### Scenario: Unfinished word
- **WHEN** a word is waiting, running, failed, or needs the user
- **THEN** its card shows that state and updates without reopening the screen
