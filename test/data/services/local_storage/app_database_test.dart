import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

const versionOneSchema = '''
CREATE TABLE words (
  id TEXT NOT NULL PRIMARY KEY,
  entered_word TEXT NOT NULL,
  lemma TEXT NOT NULL,
  lemma_key TEXT NOT NULL UNIQUE,
  transcription TEXT NOT NULL,
  studied_lang TEXT NOT NULL,
  native_lang TEXT NOT NULL,
  senses_json TEXT NOT NULL,
  model_id TEXT NOT NULL,
  created_at INTEGER NOT NULL
)''';

const versionTwoSchema = [
  '''
CREATE TABLE words (
  id TEXT NOT NULL,
  entered_word TEXT NOT NULL,
  lemma TEXT NULL,
  lemma_key TEXT NULL UNIQUE,
  studied_lang TEXT NOT NULL,
  native_lang TEXT NOT NULL,
  groups_json TEXT NULL,
  model_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id)
)''',
  '''
CREATE TABLE pipeline_runs (
  id TEXT NOT NULL,
  word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  status TEXT NOT NULL,
  error_code TEXT NULL,
  suggestion TEXT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id)
)''',
  '''
CREATE TABLE pipeline_steps (
  run_id TEXT NOT NULL REFERENCES pipeline_runs (id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  kind TEXT NOT NULL,
  argument TEXT NULL,
  status TEXT NOT NULL,
  error_code TEXT NULL,
  attempts INTEGER NOT NULL,
  next_attempt_at INTEGER NULL,
  PRIMARY KEY (run_id, position)
)''',
];

final versionThreeSchema = [
  versionTwoSchema[0],
  '''
CREATE TABLE pipeline_runs (
  id TEXT NOT NULL,
  subject_type TEXT NOT NULL,
  subject_id TEXT NOT NULL,
  type TEXT NOT NULL,
  status TEXT NOT NULL,
  error_code TEXT NULL,
  suggestion TEXT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id),
  UNIQUE (subject_type, subject_id, type)
)''',
  versionTwoSchema[2],
];

const step = StepRow(
  runId: 'run',
  position: 0,
  kind: 'classify',
  status: 'pending',
  attempts: 0,
);

const row = WordRow(
  id: 'id',
  enteredWord: 'ran',
  studiedLang: 'en',
  nativeLang: 'ru',
  modelId: 'test-model',
  createdAt: 1,
);

const run = RunRow(
  id: 'run',
  subjectType: 'word',
  subjectId: 'id',
  type: 'enrich',
  status: 'pending',
  createdAt: 1,
);

void main() {
  AppDatabase open(NativeDatabase executor) {
    final database = AppDatabase(executor);
    addTearDown(database.close);
    return database;
  }

  test('inserts and reads a word that has no content yet', () async {
    final database = open(NativeDatabase.memory());

    await database.into(database.words).insert(row);

    expect(await database.select(database.words).get(), [row]);
  });

  test('upgrading from version 1 drops old words and adds tables', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(versionOneSchema)
          ..execute(
            "INSERT INTO words VALUES ('old', 'ran', 'run', 'run', "
            "'/rʌn/', 'en', 'ru', '[]', 'm', 1)",
          )
          ..execute('PRAGMA user_version = 1'),
      ),
    );

    expect(await database.select(database.words).get(), isEmpty);
    await database.into(database.words).insert(row);
    await database.into(database.pipelineRuns).insert(run);
    expect(await database.select(database.pipelineRuns).get(), [run]);
  });

  test('upgrading from version 2 keeps words, runs and steps', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) {
          versionTwoSchema.forEach(raw.execute);
          raw
            ..execute(
              "INSERT INTO words VALUES ('id', 'ran', NULL, NULL, "
              "'en', 'ru', NULL, 'test-model', 1)",
            )
            ..execute(
              "INSERT INTO pipeline_runs VALUES "
              "('run', 'id', 'enrich', 'pending', NULL, NULL, 1)",
            )
            ..execute(
              "INSERT INTO pipeline_steps VALUES "
              "('run', 0, 'classify', NULL, 'pending', NULL, 0, NULL)",
            )
            ..execute('PRAGMA user_version = 2');
        },
      ),
    );

    expect(await database.select(database.words).get(), [row]);
    expect(await database.select(database.pipelineRuns).get(), [run]);
    expect(await database.select(database.pipelineSteps).get(), [step]);

    await database.delete(database.pipelineRuns).go();
    expect(await database.select(database.pipelineSteps).get(), isEmpty);
  });

  test('upgrading from version 3 keeps words and runs', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) {
          versionThreeSchema.forEach(raw.execute);
          raw
            ..execute(
              "INSERT INTO words VALUES ('id', 'ran', NULL, NULL, "
              "'en', 'ru', NULL, 'test-model', 1)",
            )
            ..execute(
              "INSERT INTO pipeline_runs VALUES "
              "('run', 'word', 'id', 'enrich', 'pending', NULL, NULL, 1)",
            )
            ..execute('PRAGMA user_version = 3');
        },
      ),
    );

    expect(await database.select(database.words).get(), [row]);
    expect(await database.select(database.pipelineRuns).get(), [run]);
    expect(await database.select(database.categories).get(), isEmpty);
    expect(await database.select(database.wordCategories).get(), isEmpty);
  });
}
