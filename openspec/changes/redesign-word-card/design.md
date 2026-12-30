# Design

## Context

See proposal.md. The screens already have the needed structure (`WordDetailsScreen`, `WordGroups`, `SenseCard`, `TenseTabs`); English tenses, chip groups, persons and columns match the mockups. Colours of `theme.json` are already in `ui/core/theme.dart`. Mockups are in `words-redesign.zip` at the repository root (mobile 33-40, desktop 22-29).

## Goals / Non-Goals

**Goals:** match the mockups in both themes with widget-only changes.

**Non-Goals:** changes to blocs, repositories or domain models.

## Decisions

- **One column widget in `ui/core`.** 760 px including 16 px side padding, so content is 728 px. It goes inside the scroll view, so scrolling works over the side margins. The app bar stays full width. It applies by window width, not by platform.
- **Headword in the app bar** is shown from the scroll position: visible once the large headword is above the viewport, together with the tinted bar. Widget state is enough; no bloc.
- **One translation style** shared by `ExampleText` and the text cards: `onSurfaceVariant`, directly under the sentence. Example sentences stay italic, saved texts stay upright. Today both use `colorScheme.secondary`, which is a seeded colour and not the mockup's secondary text.
- **Rounded highlight** in saved texts cannot be set with `TextStyle.backgroundColor`. Paint the rounded boxes behind the text from its selection boxes, so long and multi-word spans still wrap. A `WidgetSpan` per span was rejected: it cannot break across lines.
- **Theme.** The dark mockups draw the tab indicator in `primary` and the labels in `accentText`; change the indicator in `tabBarTheme`. Only these two screens use tabs.

## Risks / Trade-offs

- [No French mockup] → apply the same style and check that four mood tabs and two-column tables fit 390 px.
- [Painted highlight may drift with text scaling] → test with a large text scale and a span that wraps.
