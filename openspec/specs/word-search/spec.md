# word-search Specification

## Purpose

Lets the user find saved words of the active language by the word itself or by a translation, without a network connection.

## Requirements

### Requirement: Find words by text
The system SHALL list the words of the active language whose lemma, entered form or any sense translation contains the search text, ignoring surrounding spaces, newest first.

#### Scenario: Part of the word
- **WHEN** the user searches "cei"
- **THEN** "receive" is listed

#### Scenario: Entered form
- **WHEN** a word was entered as "ran" and saved as "run" and the user searches "ran"
- **THEN** "run" is listed

#### Scenario: Translation
- **WHEN** "receive" has the translation "получать" and the user searches "получ"
- **THEN** "receive" is listed

#### Scenario: Meaning is not searched
- **WHEN** the search text occurs only in a meaning, example or grammar note
- **THEN** the word is not listed

#### Scenario: Word not finished
- **WHEN** a word has no translations yet and the user searches part of the entered word
- **THEN** it is listed

#### Scenario: Only the active language
- **WHEN** French is active and the search text matches only an English word
- **THEN** nothing is listed

### Requirement: Ignore case and diacritics
Search SHALL ignore letter case and diacritics of Latin letters, treat "ё" as "е" and "œ" and "æ" as two letters, and treat both apostrophe forms alike.

#### Scenario: Missing accent
- **WHEN** the user searches "ecole" or "garcon"
- **THEN** "école" or "garçon" is listed

#### Scenario: Russian letters
- **WHEN** the user searches "еж" and a translation is "Ёж"
- **THEN** the word is listed

#### Scenario: Distinct letters stay distinct
- **WHEN** the user searches "и"
- **THEN** "й" does not match it

### Requirement: Search within the chosen categories
While categories are on, search SHALL list only matching words that are in any of them, or in every one of them when "Every tag" is chosen.

#### Scenario: Search and filter
- **WHEN** "Food" is chosen and the search text matches one word inside it and one outside
- **THEN** only the word in "Food" is listed

#### Scenario: Search with every tag
- **WHEN** "Food" and "Travel" are on with "Every tag" and the search text matches a word in one and a word in both
- **THEN** only the word in both is listed

### Requirement: All matches are reachable
Search SHALL cover every saved word, including words not yet loaded into the list, and SHALL load matches in pages.

#### Scenario: Old word
- **WHEN** the only match is older than the first page of the list
- **THEN** it is listed

#### Scenario: Many matches
- **WHEN** more words match than one page holds and the user reaches the end
- **THEN** the next older matches are appended

### Requirement: Nothing found
The system SHALL say "No words found" and "Try another word or category." when a search has no results, with or without chosen categories.

#### Scenario: No match
- **WHEN** no word matches the search text
- **THEN** both lines are shown, without an illustration

### Requirement: Reset on new word and language switch
The system SHALL clear the search when a word is added and when the active language changes.

#### Scenario: Adding while searching
- **WHEN** the user adds a word while a search is active
- **THEN** the search is cleared and the new word is visible

#### Scenario: Switching language
- **WHEN** the user switches the language while a search is active
- **THEN** the other language's list is shown without a search

### Requirement: Search control in the app bar
In a window narrower than 600 logical pixels (narrow) the app bar SHALL show a search icon that replaces the app bar with a search field having a back button and, when it has text, a clear button. In a wider one (wide) the field SHALL always be in the app bar.

#### Scenario: Open
- **WHEN** the user taps the search icon in a narrow window
- **THEN** the field replaces the app bar and the keyboard appears

#### Scenario: Back
- **WHEN** the user taps the back button or uses system back while searching in a narrow window
- **THEN** the search is cleared, the app bar returns and the screen is not left

#### Scenario: Clear
- **WHEN** the user taps the clear button
- **THEN** the text is cleared and the field stays

#### Scenario: Focus lost
- **WHEN** the field loses focus, with or without text
- **THEN** it stays

#### Scenario: Wide window
- **WHEN** the screen is shown in a wide window
- **THEN** the field is in the app bar without a back button and without taking focus

#### Scenario: Window resized
- **WHEN** the window crosses 600 pixels while the field has text
- **THEN** the text and the results stay

### Requirement: Highlight matches
While searching, the system SHALL mark in yellow every occurrence of the search text in a card's headword and translation preview, following the same rules for case and diacritics as the search.

#### Scenario: Part of the word
- **WHEN** the user searches "ap" and "apple" is listed
- **THEN** "ap" in "apple" is marked

#### Scenario: Diacritics
- **WHEN** the user searches "ecole"
- **THEN** "école" is marked whole

#### Scenario: Match not on the card
- **WHEN** a word matches only by its entered form or by a translation that the preview does not show
- **THEN** it is listed without a mark
