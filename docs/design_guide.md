# Design guide

Read this before adding or changing UI. The app uses Material 3. This guide names the code to use; the values live in `lib/ui/core`.

## Rules for adding an element

1. Use an existing theme, text style or shared widget.
2. Do not style an element locally. If the look must differ, change the theme or add a variant in `ui/core`.
3. A widget used by two features goes to `ui/core`.
4. A new style, radius or shared widget is added to this guide in the same change.

## Theme

`appTheme` in `theme.dart` builds the light and dark themes. Take colors from `Theme.of(context).colorScheme`. Use `accentText` for primary colored text and icons.

## Text styles

Named styles are `ThemeData` extensions in `theme.dart`: `Theme.of(context).itemTitleStyle`.

| Style                | Use                                              |
| -------------------- | ------------------------------------------------ |
| `headwordStyle`      | the word at the top of its page                  |
| `barTitleStyle`      | screen title in an app bar                       |
| `switcherTitleStyle` | the language name in the word list app bar       |
| `panelTitleStyle`    | title of a sheet or window                       |
| `dialogTitleStyle`   | title of a dialog                                |
| `sectionStyle`       | section heading and empty state title            |
| `itemTitleStyle`     | title of a list item: word, sense, form, variant |
| `strongStyle`        | extra bold body text                             |
| `translationStyle`   | muted text under an item title                   |

## Corner radii

| Constant        | Use                           |
| --------------- | ----------------------------- |
| `controlRadius` | chips and small controls      |
| `fieldRadius`   | text fields and inner panels  |
| `cardRadius`    | cards                         |

Radii computed from a size, painter details, the drag handle and word marks stay local.

## Shared widgets

All are in `lib/ui/core`.

| Name                                  | Use                                             |
| ------------------------------------- | ----------------------------------------------- |
| `FlatCard`                            | a card                                          |
| `SearchField`                         | a search input                                  |
| `SectionTitle`                        | heading of a settings group                     |
| `PageColumn`                          | page content with a limited width               |
| `AdaptiveGrid`                        | cards in one or more columns                    |
| `WindowFrame`, `showWindow`           | a window with a header and fixed bottom buttons |
| `showAdaptiveModal`                   | a sheet on mobile, a dialog on desktop          |
| `adaptiveScreenRoute`                 | a full screen on mobile, a dialog on desktop    |
| `PullToClose`                         | closes a sheet when its content is pulled down  |
| `DragToScroll`                        | scrolling by dragging with any pointer          |
| `bottomSafePadding`                   | bottom padding of a scrollable page or sheet    |
| `windowFieldStyle`, `windowFieldBorder` | the large text field of a window              |
| `MissingKeyDialog`                    | asks for a Gemini API key                       |
| `ChevronBackButton`                   | back button of a screen                         |
| `LanguageFlag`                        | flag of a language                              |
| `LexiconLogo`, `LexiconSymbol`        | the app logo                                    |

Parts shared by the practice sessions are in `lib/ui/practice/widgets/practice_card_parts.dart`.
