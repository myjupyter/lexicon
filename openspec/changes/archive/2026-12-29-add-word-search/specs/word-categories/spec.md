# Spec Delta

## MODIFIED Requirements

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
