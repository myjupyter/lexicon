# Spec Delta

## ADDED Requirements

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
