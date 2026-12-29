# studied-languages Specification

## Purpose

Lets the user choose which languages they study, switch between them, and keep each language's words and categories apart.

## Requirements

### Requirement: Choose languages on first launch
The system SHALL show a language selection screen until the user has chosen at least one studied language. It SHALL offer English and French as a grid of cards, each with a flag and the language's own name, and SHALL allow selecting several.

#### Scenario: Cards
- **WHEN** the app is launched for the first time
- **THEN** cards "English" and "Français" are shown with their flags, neither selected

#### Scenario: Nothing selected
- **WHEN** no card is selected
- **THEN** the user cannot continue

#### Scenario: Both selected
- **WHEN** the user selects both cards and continues
- **THEN** the word list opens with English active and both languages in the drawer

#### Scenario: Next launch
- **WHEN** the app is restarted after languages were chosen
- **THEN** the word list opens without asking again

### Requirement: Switch the active language
The system SHALL provide a drawer on the word list with a "Languages" item that expands to the studied languages, marking the active one, and SHALL let the user switch by tapping one. The word list SHALL name the active language, and the choice SHALL persist.

#### Scenario: Show languages
- **WHEN** the user taps "Languages" in the drawer
- **THEN** the studied languages are listed with the active one marked

#### Scenario: Switch
- **WHEN** French is chosen in the drawer
- **THEN** the drawer closes and the list, filter, and add action apply to French

#### Scenario: Filter on switch
- **WHEN** a category filter is chosen and the user switches language
- **THEN** the list of the other language shows all its words

#### Scenario: Restart
- **WHEN** French is active and the app is restarted
- **THEN** French is still active

### Requirement: Add and hide languages
The system SHALL provide a "My languages" screen, opened by "Manage languages" in the drawer, that lists the studied languages and lets the user add or hide them, keeping at least one. Hiding a language SHALL NOT delete its words or categories.

#### Scenario: Hide the active language
- **WHEN** French is active and the user hides it
- **THEN** English becomes active and French is not in the drawer

#### Scenario: Add back
- **WHEN** a hidden language is added again
- **THEN** its words and categories are as they were

#### Scenario: Last language
- **WHEN** only one language is studied
- **THEN** it cannot be hidden

#### Scenario: Add a language
- **WHEN** the user taps "Add language"
- **THEN** only languages not yet studied are offered

#### Scenario: Nothing to add
- **WHEN** every offered language is studied
- **THEN** "Add language" is not shown

### Requirement: Add words to the active language
The system SHALL add a new word to the active language and SHALL show that language in the add flow.

#### Scenario: Add while French is active
- **WHEN** French is active and the user adds "pain"
- **THEN** "pain" is saved as a French word and listed only under French

### Requirement: Switch language from the word list header
The word list header SHALL show the flag, the own-language name of the active language and an arrow. Tapping it SHALL list the studied languages with their flags, names and word counts, marking the active one, as a bottom sheet in a window narrower than 600 logical pixels and as a menu under the name otherwise. Adding and hiding languages SHALL stay on the "My languages" screen.

#### Scenario: Narrow window
- **WHEN** the user taps the language name in a window 390 pixels wide
- **THEN** a bottom sheet lists the studied languages

#### Scenario: Wide window
- **WHEN** the window is 1280 pixels wide
- **THEN** a menu opens under the name

#### Scenario: Pick another language
- **WHEN** the user picks French
- **THEN** the words and categories are those of French and the filter is reset
