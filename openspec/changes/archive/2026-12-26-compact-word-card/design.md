# Design

## Context

`WordDetailsScreen` builds one `WordGroupSection` per group inside a single scroll view, each with full `SenseCard`s. Groups already hold their senses, so this is a UI-only change. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:** a short card using Material 3 widgets, with header, categories and run state unchanged.

**Non-Goals:** swiping between groups, persistence, changes to `WordDetailsBloc`.

## Decisions

- **Tabs, not chips.** A scrollable `TabBar` separates parts of speech from the category chips above. Chips were rejected because two chip rows look alike.
- **No `TabBarView`.** It needs a bounded height and would break the single scroll view. Only the selected group is built below the tabs.
- **Selection and expansion are widget state**, not bloc state: they are temporary and affect no data. They survive tab switches and live updates while the screen is open.
- **Custom expandable card, not `ExpansionTile`.** The collapsed content stays in place when expanded and more is added below it, which a title/children split does not express well.
- **A chevron on every sense**, not a one-time hint: it needs no stored state and also shows the current state.
- **"US" is fixed text.** The studied language is always English and every prompt version has asked for General American, so saved words need no change.
- **Tab labels** are the part of speech; the transcription is added only when two groups share a part of speech.

## Risks / Trade-offs

- [Long examples or large fonts make six senses exceed one screen] → accepted; still far shorter than today.
- [Groups appear or change while the card is open] → the tab controller follows the group count, and the selection stays in range.
