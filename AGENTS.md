# AGENTS.md

## Project

Lexicon is a Flutter app for capturing words in a language the user is learning. Gemini (with the user's own API key) explains each word, and data is stored locally and synced to the user's own Google Drive. There is no backend.

## Architecture

Before adding or changing code in `lib/`, read `docs/arch_guide.md` and follow it.

## Layout

```
lib/
├── config/            # dependency wiring
├── data/
│   ├── services/      # API, database, device plugins
│   ├── repositories/  # source of truth
│   └── model/         # raw API/database models
├── domain/
│   ├── models/        # app models
│   └── use_cases/     # only for complex logic
└── ui/
    ├── core/          # theme and shared widgets
    └── <feature>/
        ├── view_models/  # blocs
        └── widgets/      # screens and their widgets
test/                  # mirrors lib/
testing/               # fakes and sample data shared by tests
```

Add `routing/` or `utils/` under `lib/` only when there is something to put there.

## OpenSpec

Use OpenSpec (`openspec` CLI, `openspec/` folder, OpenSpec skills) **only when the user explicitly asks for it**. Do not start proposals, specs, or apply workflows on your own initiative. Otherwise, work directly on the request.

## Workflow

Run these checks for every change, and fix any issues before you call the change done or commit it:

1. Lint: `flutter analyze`
2. Tests: `flutter test`

Do not leave new analyzer warnings or failing tests behind.
