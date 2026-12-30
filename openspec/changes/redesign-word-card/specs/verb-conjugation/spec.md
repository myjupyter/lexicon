# Spec Delta

## ADDED Requirements

### Requirement: Conjugation screen layout
The system SHALL show under the title "Conjugation" the lemma, equal-width tabs, a chip for each aspect group when the tab has more than one, and a rounded table. In windows wider than 760 logical pixels these SHALL be in a centred column of that width, including 16 pixel side padding.

#### Scenario: Aspect chips
- **WHEN** the user opens an English tab
- **THEN** "Simple · Continuous" is selected and marked with a check, and "Perfect · Continuous" can be chosen

#### Scenario: Desktop window
- **WHEN** the screen is shown in a window 1280 pixels wide
- **THEN** its content is 728 pixels wide and centred

#### Scenario: French verb on a phone
- **WHEN** a French conjugation is shown in a window 390 pixels wide
- **THEN** all mood tabs and each table fit without horizontal scrolling
