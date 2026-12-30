# Tasks

Every task ends with `flutter analyze` and `flutter test` passing, then a commit.

## 1. Remove duplication without visible change

- [x] 1.1 Add the radius constants and the named text styles (`itemTitleStyle`, `panelTitleStyle`, `strongStyle`) and replace the matching inline styles and radii in all widgets; verify a search finds no hand-written title styles outside `ui/core`
- [x] 1.2 Move the shared parts of the card and gap-fill sessions into `practice_card_parts.dart`; verify both session test files pass unchanged
- [x] 1.3 Add one bottom safe area padding helper and one "drag to scroll" scroll behavior and use them; verify existing tests pass unchanged
- [x] 1.4 Write `docs/design_guide.md` with the text styles, radii, existing shared widgets and the rules for adding a new element (see design.md), and add a line to `AGENTS.md` to read it and follow it before adding or changing UI; verify every name in the guide exists in `lib/`

## 2. Component themes

- [x] 2.1 Add the chip theme and remove per-widget chip styling (8 px radius for input chips too); verify with widget tests that filter, aspect, batch size and weekday chips share shape, fill and weight
- [x] 2.2 Add dialog and input themes, switch dialogs and windows to `surfaceContainerLow`, remove `windowSurface` and local borders, use `SearchField` for model search; verify with tests for dialog background and field radius
- [x] 2.3 Add the app bar and back icon themes and `PageAppBar`, use it on every titled screen, remove `ChevronBackButton`; verify with tests for title centering and the chevron on settings and search
- [x] 2.4 Use `FlatCard` for word tiles, practice exercises, language selection and text translation; verify with tests that a chosen language stays marked
- [x] 2.5 Describe the component themes, cards and page app bar in `docs/design_guide.md`; verify every name in the guide exists in `lib/`

## 3. Shared widgets

- [x] 3.1 Add `ConfirmationDialog` and use it for word deletion, forgetting a word, category deletion and the missing key prompt; verify the dialog tests, including the error color on both deletions
- [x] 3.2 Add `EmptyState` and use it for the empty word list, nothing found, no categories and the failed gap-fill session; verify with tests for each message and action
- [x] 3.3 Add the confirmation dialog and empty state to `docs/design_guide.md`; verify every name in the guide exists in `lib/`

## 4. One modal helper

- [x] 4.1 Merge the window helpers into `showAdaptiveModal` with width deciding the form, and move the window button style into it; verify add-word, category and window frame tests in narrow and wide windows
- [x] 4.2 Move the settings, practice, sign-in, language level and language switcher sheets to it; verify with a test that each is a sheet at 500 px and a dialog at 1000 px
- [x] 4.3 Add the sheet or dialog rule and window buttons to `docs/design_guide.md`; verify every name in the guide exists in `lib/`

- [x] 4.4 Add `test/ui/design_system_test.dart` that fails on local font weights and radii outside `ui/core`, add named styles for what is still written by hand, and mention the test in `docs/design_guide.md`; verify it passes, and fails when a `FontWeight` is added to a feature widget

## 5. Integration check

- [ ] 5.1 Run the app on a phone simulator and macOS, in light and dark, and open every screen, sheet and dialog; verify against `specs/design-system/spec.md` and fix what differs
