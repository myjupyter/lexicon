# Design

## Context

See proposal.md. Today `WordSearch` shows a field under the app bar, `CategoryFilterSheet` and `WordCategoriesSheet` share `CategorySheet`, `CategoriesScreen` edits and deletes, and `CategoryDialog` takes the icon from a one-character text field. `showAdaptiveModal` picks sheet or dialog by platform.

Design sources are `words-redesign.zip` (screens and `theme.json`) and `lexicon-empty.zip` (illustration) in the repository root. Both are untracked, so tasks name what to take from them.

## Goals / Non-Goals

**Goals:** the specified behaviour, following `docs/arch_guide.md`.

**Non-Goals:** routing, database migrations, changing the platform rule of other modals.

## Decisions

### Width decides the layout
One helper in `ui/core` answers whether the window is at least 600 wide. The words header, the grid and the category window use it; `isDesktop` stays for everything else. Platform checks would leave a narrow desktop window with a desktop layout.

### Category window
One widget in `ui/categories` with two modes, filter and assign, plus an edit toggle. It replaces `CategoryFilterSheet`, `CategorySheet`, `CategorySearch`, `WordCategoriesSheet` and `CategoriesScreen`.

- The filter draft is bloc state, seeded from the applied filter. "Show words" sends `WordsBloc` one event with the whole set. Deleted ids leave the draft and the applied filter.
- Assign mode keeps using `WordCategoriesBloc`.
- Edit and delete use `CategoriesBloc`.

`WordsBloc` holds the applied categories apart from the ones switched on; chips change only the latter. A separate edit screen was rejected: the design keeps one window.

### Search header
`WordSearch` keeps the controller and provides the app bar. In a narrow window the search bar is shown when opened or when the query is not empty, inside a `PopScope` so system back closes it. The hide-on-blur behaviour is removed.

### Highlighting
`utils/search_key.dart` gets a function returning the ranges of a query in the original text. It maps folded positions back, because folding drops combining marks and turns `œ` into `oe`. Colours live in the theme: `#FFE58A` in light and `#6B5A00` in dark, behind unchanged text colour.

### Grid
The list stays a lazy builder; each item is a row of N equal cards with intrinsic height, N from a minimum card width of 260 and a gap of 12. `AdaptiveGrid` was rejected: it builds all children. A fixed-extent grid was rejected: cards with a state mark are taller.

### Chips with a mouse
The chip row enables mouse drag scrolling, which Flutter leaves off by default.

### Emoji data
`emoji_picker_flutter` 5.0.1 (MIT) supplies `emojiSetEnglish`, `emojiSetRussian` and `emojiSetFrance` as constants. Only these three sets are referenced, so other locales are tree-shaken. Its picker widget is not used: the window follows the design with our own lazy grid. On Android its `filterUnsupported` hides glyphs the device cannot draw.

The package is wrapped by a service in `data/services/emoji/` behind an interface in `domain/models/`. Both sets are merged by glyph; each contains duplicates.

Alternatives: the system emoji keyboard has no common API across platforms; a hand-made list cannot cover all emoji.

### Suggestions
A pure use case. It folds the name with `foldForSearch`, then matches words against a curated RU/EN table of topic stems (so "путешествия" matches), and fills the rest with emoji having a keyword equal to a word of three letters or more. Package keywords alone are not enough: "travel" misses 🗺️ and "путешествие" misses ✈️.

The choice and whether it is manual are `CategoryFormBloc` state. A manual emoji outside the suggestions takes the last offered place. `Category.icon` stays a nullable string.

### Theme and assets
`outline`, `error` and `onError` from `theme.json` go into `_colorScheme`. The illustration PNGs go to `assets/images/` with resolution variants; SVG would need another dependency.

## Risks / Trade-offs

- [A match only in a translation outside the preview is not marked] → accepted, stated in the spec.
- [Windows cannot draw flag emoji] → they appear as letters; accepted.
- [New `outline` changes field and button borders everywhere] → check other screens in both themes.
- [The package brings a native plugin to every platform] → build at least macOS and Android after adding it.
