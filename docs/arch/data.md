# Data model

SQLite through Drift, tables in `lib/data/models/`.

```mermaid
erDiagram
    words ||--o{ word_categories : has
    categories ||--o{ word_categories : has
    words ||--o{ word_contexts : has
    contexts ||--o{ word_contexts : has
    words ||--o{ word_progress : has
    words ||--o{ review_events : has
    pipeline_runs ||--o{ pipeline_steps : has

    words {
        text id PK
        text enteredWord
        text lemma
        text studiedLang
        text nativeLang
        text groupsJson
        text variantsJson
        bool isReady
        int updatedAt
        int deletedAt
    }
    categories {
        text id PK
        text name
        text language
        text icon
        int updatedAt
        int deletedAt
    }
    contexts {
        text id PK
        text text
        text translation
    }
    word_contexts {
        text wordId FK
        text contextId FK
        text rangesJson
        int groupIndex
        int senseIndex
    }
    word_progress {
        text wordId PK
        text exerciseType PK
        int halfPoints
        int dueDay
    }
    review_events {
        text id PK
        text wordId FK
        text result
    }
    practice_schedules {
        text exerciseType PK
        text studiedLang PK
        int weekdays
        int batchSize
    }
    pipeline_runs {
        text id PK
        text subjectType
        text subjectId
        text type
        text status
        text lane
    }
    pipeline_steps {
        text runId PK
        int position PK
        text kind
        text status
        int attempts
    }
```

`pipeline_runs.subjectId` points to a word, a context or a language, depending on `subjectType`. There is no foreign key.

## Ids and deletion

- A word id is `uuidv5(lemma key, studied language)`. A word is added with a random id and `isReady = false`. When its enrichment run is done, `WordRepository.markReady` swaps the id once, so the id never changes under a running pipeline.
- A category id is `uuidv5(name key, language)`, so a rename creates a new row and marks the old one as deleted.
- Deleted ready words and categories stay with `deletedAt` set. Every read must skip them.
