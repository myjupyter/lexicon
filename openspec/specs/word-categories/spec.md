# word-categories Specification

## Purpose

Lets the user organise saved words with their own tags and narrow the word list to one of them, without a network connection.

## Requirements

### Requirement: Create a category
The system SHALL let the user create a category with a name of 1 to 30 characters and an optional icon of one emoji. Names SHALL be unique within a studied language regardless of letter case and surrounding spaces.

#### Scenario: With an icon
- **WHEN** the user saves the name "Food" with the icon "🍎"
- **THEN** the category is listed as "🍎 Food"

#### Scenario: Without an icon
- **WHEN** the user saves a name and no icon
- **THEN** the category is created and shows its name only

#### Scenario: Taken name
- **WHEN** "Еда" exists and the user enters "еда"
- **THEN** it is not saved and the user is told the name is taken

#### Scenario: Same name in another language
- **WHEN** "Food" exists for English and the user creates "Food" while French is active
- **THEN** a separate French category is created

### Requirement: Assign categories to a word
The system SHALL let the user add and remove any number of categories on a saved word from its card, whatever its enrichment state, and SHALL show all of them on the card.

#### Scenario: Several categories
- **WHEN** the user selects "Food" and "Travel" for a word
- **THEN** both are shown on its card

#### Scenario: Create while assigning
- **WHEN** the user creates a category from a word's category sheet
- **THEN** it is created and assigned to that word

#### Scenario: Word deleted
- **WHEN** a word with categories is deleted
- **THEN** the categories remain and their word counts decrease

### Requirement: Filter the word list
The system SHALL let the user show all words or only those in any of the chosen categories, choosing one or several from a list, opened by a filter icon in the app bar, with the number of words in each. It SHALL start with all words. While categories are chosen it SHALL show each of them above the list, in a row that scrolls sideways.

#### Scenario: Filtered list
- **WHEN** the user chooses "Food"
- **THEN** only words in "Food" are listed, newest first

#### Scenario: Several categories chosen
- **WHEN** the user chooses "Food" and "Travel"
- **THEN** words in either of them are listed once each

#### Scenario: Empty category
- **WHEN** none of the chosen categories has words
- **THEN** the list says that they have no words yet

#### Scenario: Adding a word while filtered
- **WHEN** the user adds a word while a category is chosen
- **THEN** the list returns to all words so the new word is visible

#### Scenario: No filter
- **WHEN** no category is chosen
- **THEN** no row is shown above the list

#### Scenario: Tap a chosen category
- **WHEN** the user taps a chosen category above the list
- **THEN** the filter list opens

### Requirement: Create from the filter list
The system SHALL let the user create a category from the list used to filter words, including when no words are saved.

#### Scenario: No words yet
- **WHEN** the user has no words and creates a category from the filter list
- **THEN** it is listed there with zero words

### Requirement: Search categories
The system SHALL let the user search categories by part of the name, regardless of letter case, wherever categories are listed: the filter list, a word's category sheet and the category screen.

#### Scenario: Matching name
- **WHEN** "Food" and "Travel" exist and the user searches "tra"
- **THEN** only "Travel" is listed among the categories

#### Scenario: No match
- **WHEN** no category name contains the search text
- **THEN** the list says that no categories match

### Requirement: Load the word list in pages
The system SHALL load the word list newest first in pages, continuing after the last loaded word as the user scrolls, with the chosen categories applied to every page.

#### Scenario: Scrolling to the end
- **WHEN** more words match than are loaded and the user reaches the end of the list
- **THEN** the next older words are appended

#### Scenario: Filtered pages
- **WHEN** a category is chosen whose words are older than the first page of all words
- **THEN** they are listed

### Requirement: Edit a category
The system SHALL let the user change the name and icon of a category, keeping its words.

#### Scenario: Rename
- **WHEN** the user renames "Food" to "Kitchen"
- **THEN** every word that had "Food" shows "Kitchen"

### Requirement: Delete a category
The system SHALL let the user delete a category after a confirmation that states how many words have it. Words SHALL NOT be deleted.

#### Scenario: Confirmed
- **WHEN** the user confirms deleting a category with 23 words
- **THEN** the category disappears from the list and from those words, and the words stay

#### Scenario: Cancelled
- **WHEN** the user cancels
- **THEN** nothing changes

#### Scenario: Chosen filter deleted
- **WHEN** the only category filtering the list is deleted
- **THEN** the list shows all words

### Requirement: Categories are kept on the device
Categories and their assignments SHALL survive app restarts and SHALL be usable without a network connection.

#### Scenario: Offline after restart
- **WHEN** the app is restarted with no network
- **THEN** categories and assignments are shown and can be changed

### Requirement: Categories belong to a language
The system SHALL give each studied language its own categories and SHALL list, count, and assign only the categories of the active language or of the word being viewed.

#### Scenario: Other language
- **WHEN** "Travel" was created for English and French is active
- **THEN** "Travel" is not listed in the filter, the category screen, or a French word's category sheet
