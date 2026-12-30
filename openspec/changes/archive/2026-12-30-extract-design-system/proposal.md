# Proposal

## Why

Widgets style themselves one by one, so the same element looks different from screen to screen: four kinds of cards, three back buttons, differently styled dialogs and chips, and three ways to open a sheet or dialog. `FontWeight.w800` is written by hand 38 times, and the two practice screens copy each other's parts. Every new screen adds another variant.

## What Changes

- Name the shared text styles and corner radii in `lib/ui/core`, and use them everywhere.
- Style chips, dialogs, text fields, app bars and the back button through Material 3 component themes.
- Add shared widgets: page app bar, confirmation dialog, empty state.
- Share the parts the card and gap-fill sessions have in common.
- Add `docs/design_guide.md` describing the design system, and point `AGENTS.md` to it, so that new interface elements follow it.
- Add a test that fails on local font weights or corner radii outside `lib/ui/core`.
- Replace the three modal helpers with one that picks a sheet or a dialog by window width (600 px).
- Unify the look, taking the redesigned word card as the reference. Visible changes:
  - Screen titles are centred, 20 px extra bold, and back is a chevron everywhere.
  - Dialogs share one background and title style; destructive actions are red.
  - Chips share shape, selected fill and weight.
  - Practice, language and word list cards are flat with a 16 px radius.
  - Text fields have a 12 px radius.
  - Buttons in every sheet and dialog window are 48 px tall.
  - On a narrow desktop window, settings and practice sheets appear as bottom sheets instead of dialogs; on a wide touch screen, as dialogs.

## Capabilities

### New Capabilities
- `design-system`: how common interface elements look and behave across all screens.

### Modified Capabilities

None. The existing window rules already use the 600 px breakpoint.

## Impact

- `lib/ui/core` (theme and shared widgets) and nearly every `lib/ui/*/widgets` folder.
- Widget tests that look for specific widget types or assume a platform decides between sheet and dialog.
- `AGENTS.md` and a new `docs/design_guide.md`.
- No changes to blocs, data, domain or dependencies.
- Builds on `redesign-word-card`, which should be merged first.

## Out of Scope

- New screen layouts or redesigns beyond the list above.
- Color palette, font and illustrations.
- Spacing tokens and a shared loading indicator.
- The segmented controls, the card view switch and the two levels of section headings.
- How practice sessions open (full screen or fixed-size dialog).
- A separate design system package.
