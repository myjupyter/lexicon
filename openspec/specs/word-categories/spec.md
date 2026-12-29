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
The system SHALL let the user show all words or only those in any of the chosen categories, with the category window, and switch applied ones on and off with the chips. The window SHALL show "All words" with the total and each category with its count, and SHALL apply its selection only on "Show words". The list SHALL start with all words.

#### Scenario: Filtered list
- **WHEN** the user chooses "Food"
- **THEN** only words in "Food" are listed, newest first

#### Scenario: Several categories chosen
- **WHEN** the user chooses "Food" and "Travel"
- **THEN** words in either of them are listed once each

#### Scenario: Apply from the window
- **WHEN** the user checks "Food" in the window and taps "Show words"
- **THEN** the window closes, the "Food" chip is shown and the list is filtered

#### Scenario: Selection not applied yet
- **WHEN** the user checks a category and has not tapped "Show words"
- **THEN** the list behind the window is unchanged

#### Scenario: Discard
- **WHEN** the user changes the checkboxes and closes with the cross, a swipe or a tap outside
- **THEN** the filter stays as it was

#### Scenario: Empty category
- **WHEN** none of the chosen categories has words
- **THEN** the list says that they have no words yet

#### Scenario: No filter
- **WHEN** no category is chosen
- **THEN** the "All" chip is active

#### Scenario: Tap a chosen category
- **WHEN** the user taps an active category chip
- **THEN** it is switched off and stays in the row

#### Scenario: All words in the window
- **WHEN** the user checks "All words"
- **THEN** every category is unchecked and the window stays open

#### Scenario: Adding a word while filtered
- **WHEN** the user adds a word while a category is chosen
- **THEN** the list returns to all words so the new word is visible

### Requirement: Create from the filter list
The system SHALL let the user create a category from the category window, including when no words are saved. A category created while filtering SHALL NOT be checked automatically.

#### Scenario: No words yet
- **WHEN** the user has no words and creates a category from the window
- **THEN** it is listed there with zero words

#### Scenario: Selection kept
- **WHEN** "Food" is checked but not applied and the user creates "Travel"
- **THEN** "Food" stays checked and "Travel" is unchecked

### Requirement: Search categories
The category window SHALL have a search field that narrows the list by part of the name, regardless of letter case, in both selection and edit mode. When nothing matches it SHALL say "No categories found" and offer to create a category with that name.

#### Scenario: Matching name
- **WHEN** "Food" and "Travel" exist and the user searches "tra"
- **THEN** only "Travel" is listed

#### Scenario: No match
- **WHEN** the user searches "travel" and no name contains it
- **THEN** "No categories found" and "+ Create “travel”" are shown

#### Scenario: Create from search
- **WHEN** the user taps "+ Create “travel”"
- **THEN** the new category form opens with the name "travel"

#### Scenario: Partial match
- **WHEN** at least one name contains the search text
- **THEN** no create offer is shown

#### Scenario: Selection survives search
- **WHEN** a checked category is hidden by the search and the user applies
- **THEN** it is still part of the filter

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
The system SHALL let the user delete a category in edit mode after a confirmation titled "Delete “name”?" that says "Words in this category will stay in All words." Words SHALL NOT be deleted.

#### Scenario: Confirmed
- **WHEN** the user confirms deleting a category with words
- **THEN** the category disappears from the list, the chips and those words, and the words stay

#### Scenario: Cancelled
- **WHEN** the user cancels
- **THEN** nothing changes

#### Scenario: Chosen filter deleted
- **WHEN** the only category filtering the list is deleted
- **THEN** the list shows all words, even if the window is then closed without "Show words"

### Requirement: Categories are kept on the device
Categories and their assignments SHALL survive app restarts and SHALL be usable without a network connection.

#### Scenario: Offline after restart
- **WHEN** the app is restarted with no network
- **THEN** categories and assignments are shown and can be changed

### Requirement: Categories belong to a language
The system SHALL give each studied language its own categories and SHALL list, count, and assign only the categories of the active language or of the word being viewed.

#### Scenario: Other language
- **WHEN** "Travel" was created for English and French is active
- **THEN** "Travel" is not listed in the chips, the category window, or a French word's card

### Requirement: Category chips
The system SHALL show above the word list a pinned "Categories" button, which opens the category window and carries the number of applied categories, followed by a sideways-scrolling row with "All" and then each category applied in the category window, by name, with its emoji when it has one, oldest first. Tapping a chip SHALL switch that category on or off in the list without removing the chip. "All" SHALL switch them all off and SHALL be active exactly when none is on. While two or more are on, the screen SHALL show a switch between "Any tag", the default, and "Every tag"; the choice SHALL NOT persist across launches. Chips SHALL be removed only by unchecking them in the window, by "Clear" or "All words" in the window, or by deleting the category.

#### Scenario: Nothing applied
- **WHEN** no category is applied
- **THEN** the row holds "All" only and all words are listed

#### Scenario: Apply two
- **WHEN** the user applies "Food" and "Travel" in the window
- **THEN** both chips are shown and on, and words in either are listed once each

#### Scenario: Switch without removing
- **WHEN** the user taps "All" or an active chip
- **THEN** the list changes and every applied chip stays

#### Scenario: Every chosen category
- **WHEN** two chips are on and the user chooses words in every one
- **THEN** only words that are in both are listed

#### Scenario: Clear
- **WHEN** the user taps "Clear" in the window
- **THEN** the window closes, the row holds "All" only and all words are listed

#### Scenario: No categories
- **WHEN** the active language has no categories
- **THEN** the "Categories" button and "All" are shown

#### Scenario: Row wider than the window
- **WHEN** the chips do not fit and the user drags the row with a finger or a mouse
- **THEN** the row scrolls

### Requirement: One category window
The system SHALL open one category window from the "Categories" button before the chips and from a word's card. It SHALL list the categories with their word counts, search them, create them, and offer an edit mode. It SHALL be a bottom sheet in a window narrower than 600 logical pixels and a centred dialog otherwise.

#### Scenario: Narrow window
- **WHEN** the user opens it in a window 599 pixels wide
- **THEN** it is a bottom sheet

#### Scenario: Wide window
- **WHEN** the user opens it in a window 600 pixels wide
- **THEN** it is a dialog

#### Scenario: Edit mode
- **WHEN** the user taps "Edit"
- **THEN** the title is "Edit categories" and each category shows its word count, an edit button and a delete button

#### Scenario: Leave edit mode
- **WHEN** the user taps "Done" in edit mode
- **THEN** the selection list returns with the selection unchanged

#### Scenario: No categories
- **WHEN** there are no categories
- **THEN** the window says "No categories yet" and offers "New category"

### Requirement: Assign in the category window
Opened from a word's card, the window SHALL show a checkbox per category without "All words", SHALL apply each change at once, and SHALL close with "Done".

#### Scenario: Immediate
- **WHEN** the user checks "Food" and closes the window by any means
- **THEN** the word has "Food"

#### Scenario: Created from the card
- **WHEN** the user creates a category from this window
- **THEN** it is assigned to the word
