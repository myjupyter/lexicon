# Data model

SQLite through Drift, tables in `lib/data/models/`.

```mermaid
erDiagram
    words ||--o{ word_categories : has
    categories ||--o{ word_categories : has
    words ||--o{ word_contexts : has
    contexts ||--o{ word_contexts : has
    words ||--o{ senses : has
    senses |o--o{ word_contexts : "met in"
    senses ||--o{ review_events : has
    pipeline_runs ||--o{ pipeline_steps : has

    words {
        text id PK
        text enteredWord
        text lemma
        text studiedLang
        text nativeLang
        text groupsJson
        text variantsJson
        text modelId
        text filledBy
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
    senses {
        text id PK
        text wordId FK
        text groupId
        text partOfSpeech
        int position
        text translationsJson
        text meaning
        text grammar
        text examplesJson
        bool isLearning
        int score
        int fullStreak
        int dueDay
        int lastScoredDay
        int learnedAt
        int updatedAt
    }
    word_contexts {
        text wordId FK
        text contextId FK
        text senseId FK
        text rangesJson
        bool matched
    }
    review_events {
        text id PK
        text senseId FK
        text exerciseType
        text result
        int points
        int scoreBefore
        int scoreAfter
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

## Words and senses

- `words.groupsJson` holds the groups of a word (part of speech, transcription, forms), each with an id. Their senses are rows of `senses`, pointing to the group by `groupId`. The domain shape stays `Word -> groups -> senses`.
- Writing the content of a word never writes `isLearning` or the progress columns. A sense written again keeps its id: it is matched by id, then by meaning, then by a shared translation. An unmatched sense that is marked or practised is kept, with its group.
- `score` (0 to 10) and the other progress columns are empty until a sense is practised (`dueDay` is null). The score of a word is computed from its marked senses and never stored.
- Marking and scoring also write `words.updatedAt`, which is what screens watch.

## Ids and deletion

- A word id is `uuidv5(lemma key, studied language)`. A word is added with a random id and `isReady = false`. When its enrichment run is done, `WordRepository.markReady` swaps the id once, so the id never changes under a running pipeline.
- A category id is `uuidv5(name key, language)`, so a rename creates a new row and marks the old one as deleted.
- Group and sense ids are random. Deleting a word deletes its senses, and with them their history.
- Deleted ready words and categories stay with `deletedAt` set. Every read must skip them.
