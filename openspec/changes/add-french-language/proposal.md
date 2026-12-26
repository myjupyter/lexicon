# Proposal

## Why

Lexicon only supports English. A user who also studies French needs to keep both languages in one app, each with its own words, categories, and explanations.

## What Changes

- Add French as a second studied language next to English.
- On first launch, show a grid of language cards (flag emoji and native name: 🇺🇸 English, 🇫🇷 Français). One or both can be selected.
- Add a Material 3 navigation drawer to the word list. It switches the active language, opens the language grid to manage languages, and opens Settings.
- Give each language its own words and categories. Duplicate detection and category names are scoped to the language.
- Hiding a language hides its words and categories without deleting them. Its unfinished words stay pending until the language is added back.
- Adapt prompts and the transcription label per language (US for English, FR for French).
- A word in the wrong language is reported as `wrong_language`, as today.
- **BREAKING**: the database is recreated; saved words and categories are lost. Acceptable while the app is in development.
- **BREAKING**: the gear icon and the locked "Studied language" setting are removed.

## Out of Scope

- Word forms: gender, case, tense, conjugation, declension (separate research).
- Moving a word between languages or detecting its language automatically.
- Languages other than English and French.
- Migrating existing data.
- Native language choice on first launch; it stays in Settings.

## Capabilities

### New Capabilities
- `studied-languages`: choosing the studied languages, switching the active one, and hiding languages.

### Modified Capabilities
- `app-settings`: Settings is opened from the drawer; the studied language setting is removed.
- `word-analysis`: classification and transcription follow the word's language.
- `word-library`: the list, duplicate detection, and transcription label are per language.
- `word-enrichment`: words of hidden languages wait.
- `word-categories`: categories and filtering are per language.

## Impact

- Database schema, word and category repositories, settings storage.
- Pipeline store and worker (skipping hidden languages).
- Enrichment prompts.
- Word list, add word sheet, word details, categories and settings screens; new language selection screen and drawer.
- `compact-word-card` must be archived first: this change modifies a requirement it adds.
