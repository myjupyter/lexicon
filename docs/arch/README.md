# Architecture

Rules: [arch_guide.md](../arch_guide.md). Diagrams of the current code:

- [Pipelines](pipelines.md)
- [Data model](data.md)

## Layers

```mermaid
flowchart TB
    subgraph UI["ui/"]
        W[Widgets] --> B[Blocs]
    end
    subgraph Domain["domain/"]
        UC[Use cases]
        M[Models and interfaces]
    end
    subgraph Data["data/"]
        R[Repositories]
        S[Services]
        T[Drift tables]
    end

    B --> UC
    B --> R
    UC --> R
    R --> S
    S --> T
    S -. implement .-> M
    R -. implement PipelineStore .-> M
    C["config/dependencies.dart"] -. builds the graph .-> UI & Domain & Data
```

## Features

```mermaid
flowchart LR
    subgraph UI["ui/ (blocs by feature)"]
        app
        words
        add["add_word, from_text"]
        details["word_details, conjugation"]
        practice
        categories
        languages
        settings
        auth
    end
    subgraph UC["use cases"]
        Queue[WordQueue]
        Translator[TextTranslator]
        Practice["Practice, Reviews, GapPreparation"]
        Reminders
    end
    subgraph Repo["repositories"]
        Word
        Category
        Context
        Draft
        Language
        Settings
        Auth
    end

    app --> Queue & Reminders & Language & Settings
    words --> Queue & Word & Category
    add --> Queue & Draft
    add --> Translator & Settings
    details --> Queue & Word & Category & Context & Practice
    practice --> Practice & Reminders
    practice --> Word & Context & Language
    categories --> Category
    languages --> Language & Word
    settings --> Settings
    auth --> Auth
```

## Data and external APIs

```mermaid
flowchart LR
    subgraph Repo["repositories"]
        WR["Word, Category, Context, Pipeline"]
        PR[Practice]
        RR[Reminder]
        SR[Settings]
        PF["Language, Draft"]
        AR[Auth]
    end
    Rem["Reminders (use case)"]
    Triggers["ResumeTriggers (use case)"]

    DB[("AppDatabase<br/>SQLite / Drift")]
    Prefs[(SharedPreferences)]
    Key["KeyStore<br/>secure storage"]
    LM["LanguageModel<br/>Gemini / Anthropic / OpenAI-compatible"]
    AG["AuthGateway<br/>Google Sign-In"]
    NG["NotificationGateway<br/>local notifications"]
    CS["ConnectivitySource<br/>connectivity_plus"]

    WR --> DB
    PR --> DB & Prefs
    RR --> DB & Prefs
    PF --> Prefs
    SR --> Prefs & Key & LM
    LM --> Key
    LM -->|HTTPS| API([AI provider API])
    AR --> AG & Prefs
    Rem --> RR & NG
    Triggers --> CS
```

`EmojiCatalog` (emoji_picker_flutter) is used by the `categories` blocs directly through its domain interface.

Google Drive sync is not implemented yet: only sign-in exists.
