# Spec Delta

## ADDED Requirements

### Requirement: Category chips
When the active language has categories, the system SHALL show above the word list a sideways-scrolling row with "All" and then every category by name, without emoji, oldest first. Tapping a category SHALL add it to or remove it from the filter at once. "All" SHALL be active exactly when no category is chosen.

#### Scenario: Nothing chosen
- **WHEN** no category is chosen
- **THEN** "All" is active and all words are listed

#### Scenario: Choose two
- **WHEN** the user taps "Food" and then "Travel"
- **THEN** both chips are active, "All" is not, and words in either are listed once each

#### Scenario: Unchoose the last
- **WHEN** the user taps the only active category
- **THEN** "All" becomes active and all words are listed

#### Scenario: Tap All
- **WHEN** categories are chosen and the user taps "All"
- **THEN** the choice is cleared

#### Scenario: No categories
- **WHEN** the active language has no categories
- **THEN** no row is shown

#### Scenario: Row wider than the window
- **WHEN** the chips do not fit and the user drags the row with a finger or a mouse
- **THEN** the row scrolls

### Requirement: One category window
The system SHALL open one category window from the filter icon at the right of the app bar and from a word's card. It SHALL list the categories with their word counts, search them, create them, and offer an edit mode. It SHALL be a bottom sheet in a window narrower than 600 logical pixels and a centred dialog otherwise.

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

## MODIFIED Requirements

### Requirement: Filter the word list
The system SHALL let the user show all words or only those in any of the chosen categories, with chips or with the category window. The window SHALL show "All words" with the total and each category with its count, and SHALL apply its selection only on "Show words". The list SHALL start with all words.

#### Scenario: Filtered list
- **WHEN** the user chooses "Food"
- **THEN** only words in "Food" are listed, newest first

#### Scenario: Several categories chosen
- **WHEN** the user chooses "Food" and "Travel"
- **THEN** words in either of them are listed once each

#### Scenario: Apply from the window
- **WHEN** the user checks "Food" in the window and taps "Show words"
- **THEN** the window closes, the "Food" chip is active and the list is filtered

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
- **THEN** it is removed from the filter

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

### Requirement: Categories belong to a language
The system SHALL give each studied language its own categories and SHALL list, count, and assign only the categories of the active language or of the word being viewed.

#### Scenario: Other language
- **WHEN** "Travel" was created for English and French is active
- **THEN** "Travel" is not listed in the chips, the category window, or a French word's card
