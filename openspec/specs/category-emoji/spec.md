# category-emoji Specification

## Purpose

Lets the user give a category an emoji, or none, with offline suggestions from its name and a searchable list of all emoji.

## Requirements

### Requirement: Emoji is optional
The category form SHALL offer "no emoji", up to three emoji and a button that opens the full list, with exactly one of "no emoji" or an emoji selected. A new category SHALL start with "no emoji".

#### Scenario: Saved without emoji
- **WHEN** the user saves with "no emoji" selected
- **THEN** the category shows its name only

#### Scenario: Empty name
- **WHEN** the form opens with no name
- **THEN** it offers 📚, 🏠 and 🍎 under "Emoji (optional)" with "no emoji" selected, and "Save" is disabled

### Requirement: Suggestions by name
The system SHALL suggest up to three emoji for a category name in Russian or English, ignoring letter case, without a network connection, and SHALL update them as the name changes.

#### Scenario: English name
- **WHEN** the user types "travel" in a new category
- **THEN** ✈️, 🧳 and 🗺️ are offered under "Suggested for “travel”" and ✈️ is selected

#### Scenario: Russian name
- **WHEN** the user types "путешествия"
- **THEN** ✈️, 🧳 and 🗺️ are offered and ✈️ is selected

#### Scenario: No match
- **WHEN** the name matches nothing and the user has not chosen an emoji
- **THEN** 📚, 🏠 and 🍎 are offered and "no emoji" is selected

### Requirement: Manual choice is kept
Once the user taps an offered emoji, "no emoji" or picks from the list, the system SHALL NOT change the selection when the name changes. The saved value of an edited category, including "no emoji", SHALL count as a manual choice.

#### Scenario: Rename after choosing
- **WHEN** the user picks 🧳 and then changes the name
- **THEN** 🧳 stays selected and offered, whatever the suggestions

#### Scenario: Chosen no emoji
- **WHEN** the user taps "no emoji" and then types "travel"
- **THEN** "no emoji" stays selected

#### Scenario: Edit a category
- **WHEN** the user opens the edit form of a category with an emoji
- **THEN** that emoji is selected and renaming does not replace it

#### Scenario: Emoji saved before this change
- **WHEN** a category has an icon that is not in the list
- **THEN** it is shown selected and is kept on save

### Requirement: Full emoji list
The "+" button SHALL open a "Choose emoji" window with a search field, the 30 featured emoji of the design first and then every other emoji the device can show, with "No emoji" and "Cancel". Search SHALL work offline on Russian, English and French names.

#### Scenario: Pick
- **WHEN** the user taps an emoji
- **THEN** the window closes and it is selected in the form

#### Scenario: Search in either language
- **WHEN** the user searches "чемодан" or "luggage"
- **THEN** 🧳 is listed

#### Scenario: Current choice
- **WHEN** the window opens while ✈️ is selected
- **THEN** ✈️ is marked in the list

#### Scenario: No emoji
- **WHEN** the user taps "No emoji"
- **THEN** the window closes and "no emoji" is selected

#### Scenario: Cancel
- **WHEN** the user taps "Cancel"
- **THEN** the form's selection is unchanged
