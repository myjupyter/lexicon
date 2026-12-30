# Design

## Context

`lib/ui/core/theme.dart` themes the FAB, bottom sheet handle, text and outlined buttons, tabs and floating labels. It has no themes for chips, dialogs, fields, app bars or action icons. Named text styles exist as `ThemeData` extensions, but only the word card and conjugation use them.

Three helpers open sheets or dialogs: `showWindow` (`window_frame.dart`, by width), `showCategoryWindow` (`category_window.dart`, by width) and `showAdaptiveModal` (`adaptive_modal.dart`, by platform). `language_switcher.dart` also calls `showModalBottomSheet` itself. `_isSheet` and the 560 px width are copied between them.

No golden tests exist. Widget tests find some elements by type (`Card`, `Dialog`, `BottomSheet`, `ChoiceChip`).

The work starts from `redesign-word-card`.

## Goals / Non-Goals

**Goals:**
- One place for each style decision, so a new screen looks right without local styling.
- First remove duplication without visible change, then unify the look.

**Non-Goals:**
- See "Out of Scope" in proposal.md.

## Decisions

**Theme first, wrappers second.** Chips, dialogs, fields, app bar and back icon go into `ThemeData` (`chipTheme`, `dialogTheme`, `inputDecorationTheme`, `appBarTheme`, `actionIconTheme`). Plain Material widgets then look right by default. Wrapper widgets for every component were rejected: more code and easy to bypass. With `actionIconTheme`, `ChevronBackButton` is no longer needed.

**Extend the named text styles, leave `textTheme` alone.** Changing `textTheme` sizes would restyle every Material widget at once. `variantTitleStyle` becomes `itemTitleStyle` (17) and serves word tiles, senses, forms and variants. Add `panelTitleStyle` (window and sheet titles) and `strongStyle` (extra bold body text). `sectionStyle` also serves empty state titles.

**Three radii.** 8 (chips, small controls), 12 (fields, inner panels), 16 (cards). Radii computed from a size, painter details, the drag handle and word marks stay local.

**Cards.** `FlatCard` gets an optional color, because a card on a window background needs a higher tone (text translation) and a chosen language needs `secondaryContainer`. The outlined attributes card on the word card stays.

**Buttons.** The 48 px window button style moves out of `WindowFrame` into the modal host, so every window gets it. It is not global: inline buttons keep their size.

**One modal helper.** `showAdaptiveModal` takes over: width decides, one barrier that closes on tap outside, keyboard inset, optional drag handle and pull to close, themes captured from the caller. `showWindow` and `showCategoryWindow` become thin calls to it or are removed. Width was chosen over platform because the existing specs already use 600 px. `adaptiveScreenRoute` stays by platform.

**Shared widgets live where they are used.** `PageAppBar`, `ConfirmationDialog` and `EmptyState` go to `ui/core`. The session counter bar, answer field, part-of-speech label and save error go to `practice/widgets/practice_card_parts.dart`, since only practice uses them.

**Surface color.** Dialogs and windows use `surfaceContainerLow`, as the redesign and add-word window do. Only the light theme changes; `windowSurface` is then removed.

**A guide next to the architecture guide.** `docs/design_guide.md` says which text style, radius, theme or shared widget to use and when to add a new one. It names the code instead of copying values, so it does not drift. Its purpose is that new elements follow the system, so it states the rules for adding one:

1. Use an existing theme, style or shared widget.
2. Do not style an element locally; if the look must differ, change the theme or add a variant in `ui/core`.
3. A widget used by two features goes to `ui/core`.
4. A new style, radius or shared widget is added to the guide in the same change.

`AGENTS.md` asks to read it before changing UI, as it already does for `docs/arch_guide.md`. Putting the rules into `AGENTS.md` itself was rejected: it is loaded in every session and should stay short.

**A test guards the rules.** `test/ui/design_system_test.dart` reads the sources under `lib/ui` and fails on `FontWeight.`, `BorderRadius.circular` or `Radius.circular` outside `ui/core`, naming the file and line. Exceptions (for example the word selection marks and the share bar in the session summary) are listed in the test per file, each with a reason; an exception that no longer matches also fails, so the list does not rot. A custom lint plugin was rejected: it adds a dependency for two checks. The test does not catch every kind of local styling, so the guide still applies. It comes after the cleanup, when the code can pass it.

## Risks / Trade-offs

- A theme changes widgets nobody listed (for example `InputChip`, time picker chips) → check every screen in the running app, both themes, phone and desktop.
- Merging modal helpers can break closing, scrolling or keyboard insets → it is its own task group, last, with tests for each window in both widths.
- Tests that rely on widget types or platform will fail → update them in the task that causes it.
- Replacing inline styles can shift line height slightly where the base style differs → accept, and check in the app.
