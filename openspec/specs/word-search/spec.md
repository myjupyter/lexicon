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
While categories are chosen, search SHALL list only matching words that are in any of them.

#### Scenario: Search and filter
- **WHEN** "Food" is chosen and the search text matches one word inside it and one outside
- **THEN** only the word in "Food" is listed

### Requirement: All matches are reachable
Search SHALL cover every saved word, including words not yet loaded into the list, and SHALL load matches in pages.

#### Scenario: Old word
- **WHEN** the only match is older than the first page of the list
- **THEN** it is listed

#### Scenario: Many matches
- **WHEN** more words match than one page holds and the user reaches the end
- **THEN** the next older matches are appended

### Requirement: Nothing found
The system SHALL say "No matching words" when a search has no results.

#### Scenario: No match
- **WHEN** no word matches the search text
- **THEN** "No matching words" is shown

### Requirement: Compact search control
The system SHALL show a search icon in the app bar and SHALL show the search field only after the icon is tapped, keeping it while it holds text.

#### Scenario: Open
- **WHEN** the user taps the search icon
- **THEN** the field appears with the keyboard

#### Scenario: Leave with text
- **WHEN** the field holds text and loses focus
- **THEN** it stays visible and the results stay

#### Scenario: Leave empty
- **WHEN** the field is empty and loses focus
- **THEN** it is hidden

#### Scenario: Clear
- **WHEN** the user taps the clear button of the field
- **THEN** the text is cleared, the field is hidden and the list is no longer searched

### Requirement: Reset on new word and language switch
The system SHALL clear the search when a word is added and when the active language changes.

#### Scenario: Adding while searching
- **WHEN** the user adds a word while a search is active
- **THEN** the search is cleared and the new word is visible

#### Scenario: Switching language
- **WHEN** the user switches the language while a search is active
- **THEN** the other language's list is shown without a search
