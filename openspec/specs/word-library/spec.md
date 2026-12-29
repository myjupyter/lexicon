# word-library Specification

## Purpose

Keeps the user's analysed words on the device so they can browse them, open a full card, and delete words they no longer need, without a network connection.

## Requirements

### Requirement: Duplicate prevention
The system SHALL NOT keep a second word with the same lemma (case-insensitive) in the same studied language. When the input matches a saved word of that language it SHALL open that word; when an analysed lemma matches one, it SHALL remove the new word and tell the user. A text belonging to a word that is not kept SHALL move to the saved word.

#### Scenario: Same word entered again
- **WHEN** "Run" is saved and the user submits "run"
- **THEN** no request is sent and the existing "run" card opens with a notice

#### Scenario: Inflected form of saved word
- **WHEN** "run" is saved and the user submits "ran"
- **THEN** after the check the new "ran" word is removed and a notice says "run" is already saved

#### Scenario: Same spelling in another language
- **WHEN** "pain" is saved in English and the user adds "pain" in French
- **THEN** a French "pain" is saved and both are kept

#### Scenario: Accented capitals
- **WHEN** "école" is saved and the user submits "École"
- **THEN** the existing card opens

#### Scenario: Saved word selected in a text
- **WHEN** "run" is saved and the user selects "run" in a text and saves
- **THEN** no second word is created and the text is added to the "run" card

#### Scenario: Inflected form selected in a text
- **WHEN** "run" is saved and the user selects "ran" in a text and saves
- **THEN** after the check the new word is removed and the text is added to the "run" card

### Requirement: Word list
The system SHALL list the saved words of the active language newest first. Each card SHALL show the lemma (the entered word until known), the first group's transcription, a short preview from the first senses, and a mark when the word is not finished.

#### Scenario: Ordering
- **WHEN** the user saved "run" and then "receive"
- **THEN** "receive" comes before "run"

#### Scenario: Only the active language
- **WHEN** words are saved in both languages and French is active
- **THEN** only French words are listed

#### Scenario: Preview without translations
- **WHEN** a word was saved with English as the native language
- **THEN** its card previews the beginning of its first meaning

#### Scenario: Empty library
- **WHEN** no words are saved in the active language
- **THEN** the empty state "No words yet" is shown

#### Scenario: Unfinished word
- **WHEN** a word is waiting, running, failed, or needs the user
- **THEN** its card shows that state and updates without reopening the screen

### Requirement: Word details
The system SHALL show the card with what is ready: lemma, the entered form when it differs, and the part-of-speech groups with their transcriptions and senses (translations, meaning, grammar notes, examples), plus the state of anything unfinished.

#### Scenario: Entered form differs
- **WHEN** the user opens a word entered as "ran"
- **THEN** the card shows lemma "run" and notes that it was entered as "ran"

#### Scenario: Missing optional parts are hidden
- **WHEN** an expanded sense has no translations or empty grammar notes
- **THEN** those parts are not shown

#### Scenario: Group still waiting
- **WHEN** the user opens a word with one filled group and one unfinished group and selects each in turn
- **THEN** the filled group shows its senses and the other shows its state

### Requirement: One part of speech at a time
The system SHALL show the senses of one part-of-speech group at a time and SHALL let the user switch between the groups of a word, starting with the first.

#### Scenario: Switching groups
- **WHEN** the user opens a word with a verb and a noun group and taps "Noun"
- **THEN** only the noun transcription and senses are shown

#### Scenario: Same part of speech twice
- **WHEN** a word has two noun groups pronounced differently
- **THEN** their tabs can be told apart by transcription

#### Scenario: Same part of speech and pronunciation
- **WHEN** a word has two groups with the same part of speech and transcription
- **THEN** their tabs can be told apart by gender or hint

#### Scenario: Single group
- **WHEN** a word has one group
- **THEN** its part of speech is shown without tabs

### Requirement: Accent of transcriptions
The system SHALL label the transcription on the card with the accent of the word's language: US for English and FR for French.

#### Scenario: Labelled transcription
- **WHEN** the user views a part-of-speech group of an English word
- **THEN** its transcription is marked "US"

#### Scenario: French word
- **WHEN** the user views a part-of-speech group of a French word
- **THEN** its transcription is marked "FR"

### Requirement: Collapsed senses
The system SHALL show each sense collapsed to its translations and first example sentence, both in full, and SHALL let the user expand and collapse each sense independently to see its meaning, grammar notes and all examples with translations.

#### Scenario: Collapsed sense
- **WHEN** the user views a group with several senses
- **THEN** each shows its translations and first example, without meaning, grammar notes or example translation

#### Scenario: Expansion hint
- **WHEN** the user views a sense
- **THEN** a chevron points down while it is collapsed and up while it is expanded

#### Scenario: Expand and collapse
- **WHEN** the user taps a collapsed sense, then taps it again
- **THEN** its details appear and then disappear, and other senses do not change

#### Scenario: No translations
- **WHEN** a sense has no translations
- **THEN** its collapsed form shows the full meaning and the first example

#### Scenario: Only one sense
- **WHEN** a group has one sense
- **THEN** that sense is shown expanded

#### Scenario: Nothing is remembered
- **WHEN** the user leaves the card and opens it again
- **THEN** the first group is selected and senses are in their initial state

### Requirement: Delete a word
The system SHALL let the user delete a word from its details after confirmation.

#### Scenario: Confirmed delete
- **WHEN** the user taps delete and confirms
- **THEN** the word is removed and the user returns to the list without it

#### Scenario: Cancelled delete
- **WHEN** the user taps delete and cancels
- **THEN** the word stays saved

### Requirement: Offline access
The system SHALL let the user browse the list, open details, and delete words without a network connection.

#### Scenario: Offline browsing
- **WHEN** the device is offline
- **THEN** the list and every saved card open normally

### Requirement: Persistence
Saved words SHALL survive app restarts.

#### Scenario: Restart
- **WHEN** the user saves a word and restarts the app
- **THEN** the word is still in the list

### Requirement: Save on submission
The system SHALL save a word as soon as it is submitted, close the add flow, and show the word in the list, without waiting for any request.

#### Scenario: Add while offline
- **WHEN** the device is offline and the user submits "run"
- **THEN** the sheet closes and "run" is listed as waiting

### Requirement: Choose between words spelled alike
When several variants are reported, the card SHALL list them with lemma, hint, parts of speech and gender, and SHALL let the user select one or more and confirm. The list row SHALL show that a choice is needed.

#### Scenario: Same lemma
- **WHEN** the user selects both variants of "tour"
- **THEN** one card "tour" holds the groups of both

#### Scenario: Different lemmas
- **WHEN** the user selects "être" and "suivre" for "suis"
- **THEN** two words are saved and filled

#### Scenario: Nothing selected
- **WHEN** no variant is selected
- **THEN** the choice cannot be confirmed

#### Scenario: Selected lemma already saved
- **WHEN** "être" is saved and the user selects "être" and "suivre"
- **THEN** only "suivre" is added and the user is told "être" is already saved

#### Scenario: Every selected lemma already saved
- **WHEN** all selected lemmas are saved
- **THEN** the new word is removed and an existing card opens with a notice

### Requirement: Add a variant later
The card SHALL offer the unselected variants that share its lemma and, for a word saved from a text, the other words with the same spelling, and SHALL let the user add any of them. A variant with the card's lemma SHALL join the card; one with another lemma SHALL be saved as its own word. When that lemma is already saved, no word SHALL be added and the user SHALL be told.

#### Scenario: Add the other noun
- **WHEN** only "le tour" was selected and the user adds "la tour" from the card
- **THEN** its groups appear on the card and are filled, and the filled groups are unchanged

#### Scenario: Add a word with another lemma
- **WHEN** the text resolved "suis" to "être" and the user adds "suivre" from the card
- **THEN** "suivre" is saved as its own word and filled, and the "être" card no longer offers it

#### Scenario: Added lemma already saved
- **WHEN** "suivre" is saved and the user adds "suivre" from the "être" card
- **THEN** no second word is created and the user is told "suivre" is already saved

### Requirement: Word cards
The system SHALL show each word of the list as a rounded card, in one column in a window narrower than 600 logical pixels and otherwise in as many equal columns as fit, ordered left to right and top to bottom, newest first.

#### Scenario: Narrow window
- **WHEN** the list is shown in a window 390 pixels wide
- **THEN** there is one column

#### Scenario: Desktop window
- **WHEN** the list is shown in a window 1280 pixels wide
- **THEN** there are four columns

#### Scenario: Pages
- **WHEN** the user scrolls to the end of the grid and older words exist
- **THEN** they are appended

### Requirement: Empty states
Without a search, an empty list SHALL show an illustration matching the theme with a title and a line below it. With no category chosen: "No words yet", "Add your first word to start." With categories chosen: "Choose another category or show all." and "Show all words" under "No words yet in the category", or "No words yet in these categories" for several. When "Every tag" is chosen and no word has all of the two or more categories that are on, it SHALL show "No words with every tag", a line naming them, and "Show words with any tag".

#### Scenario: Empty library
- **WHEN** the active language has no words
- **THEN** the illustration, "No words yet" and its line are shown, even if a category is chosen

#### Scenario: Empty category
- **WHEN** the one chosen category has no words and the library has some
- **THEN** the illustration and "No words yet in the category" are shown

#### Scenario: Show all words
- **WHEN** the user taps "Show all words"
- **THEN** the choice is cleared and all words are listed

#### Scenario: Little height
- **WHEN** the illustration and text do not fit the height
- **THEN** they can be scrolled

### Requirement: Circular add button
The system SHALL show the add button as a circle in the bottom right corner on every platform, keeping what a tap and a long press do.

#### Scenario: Shape
- **WHEN** the words screen is shown
- **THEN** the add button is circular at the bottom right
