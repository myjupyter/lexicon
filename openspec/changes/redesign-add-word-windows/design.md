# Design

## Context

See proposal.md. `AddWordSheet` closes itself and `WordsScreen` then opens `FromTextScreen`, a full screen or a fixed 560x640 dialog. `showAdaptiveModal` picks sheet or dialog by platform; the category window picks by width. Mocks: `words-redesign.zip` in the repository root (untracked), mobile 23-32 and desktop 12-21.

## Goals / Non-Goals

**Goals:** one window with three steps; drafts without a schema change.

**Non-Goals:** changing `showAdaptiveModal` or `adaptiveScreenRoute` for their other users; changing `WordQueue`.

## Decisions

- **One modal, step held by the widget.** The window picks sheet or dialog by `isWideWindow`, as the category window does, and switches its body. Navigation is UI logic, so no new bloc. A nested `Navigator` was rejected: it fights a window sized by its content.
- **Shared frame.** Header (back, title, close), scrollable middle, fixed bottom. The dialog is limited by the screen insets only, not by 640px. Pull-to-close moves from `category_window.dart` to `ui/core/`.
- **Two blocs stay.** `AddWordBloc` and `FromTextBloc` live as long as the window.
- **`DraftRepository` over `SharedPreferences`**, injected into both blocs, with separate entries per language for the word and the text so the blocs never overwrite each other. The text entry holds the field text and, apart from it, the confirmed text, items, open expression, translation with its native language, and current step. A drift table was rejected: it needs a migration for throwaway data.
- **Selection model.** `items` plus a separate `open` set of token indices replace `isExpressionMode` and `openItem`.
- **Restored translation** is reused only for the same native language. If it is missing on word selection, it is requested again.
- **Word pills.** Rounded padded highlights need inline widgets instead of `TextSpan.backgroundColor`. Line breaks of the source text are kept. Trailing punctuation is inside the pill but not in the saved word.
- **Colors.** Open expression uses `primary`; items use `primaryLight` in light theme and a new muted blue in dark (about `#334893`, sampled from the mock; not in `theme.json`).
- **States absent from the mocks** (errors, translation loading and retry) keep their current look and wording.

## Risks / Trade-offs

- A save can finish after the window is closed → clear the draft in the bloc regardless of the window.
- 2000 characters give a few hundred inline widgets → check scrolling on a device with the longest text.
- A draft written on each keystroke → writes are small; apply them in order.
- An unfinished expression is lost on save → accepted by the user.
