# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Categories belong to a language
The system SHALL give each studied language its own categories and SHALL list, count, and assign only the categories of the active language or of the word being viewed.

#### Scenario: Other language
- **WHEN** "Travel" was created for English and French is active
- **THEN** "Travel" is not listed in the filter, the category screen, or a French word's category sheet
