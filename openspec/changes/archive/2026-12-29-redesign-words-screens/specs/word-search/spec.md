# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Nothing found
The system SHALL say "No words found" and "Try another word or category." when a search has no results, with or without chosen categories.

#### Scenario: No match
- **WHEN** no word matches the search text
- **THEN** both lines are shown, without an illustration

### Requirement: Search within the chosen categories
While categories are on, search SHALL list only matching words that are in any of them, or in every one of them when "Every tag" is chosen.

#### Scenario: Search and filter
- **WHEN** "Food" is chosen and the search text matches one word inside it and one outside
- **THEN** only the word in "Food" is listed

#### Scenario: Search with every tag
- **WHEN** "Food" and "Travel" are on with "Every tag" and the search text matches a word in one and a word in both
- **THEN** only the word in both is listed

## REMOVED Requirements

### Requirement: Compact search control
**Reason**: The field now replaces the app bar in narrow windows and is permanent in wide ones.
**Migration**: See "Search control in the app bar".
