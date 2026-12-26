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
  wordId: 'id',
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

  test('deleting a word deletes its run and steps', () async {
    final database = open(NativeDatabase.memory());
    await database.into(database.words).insert(row);
    await database.into(database.pipelineRuns).insert(run);
    await database
        .into(database.pipelineSteps)
        .insert(
          const StepRow(
            runId: 'run',
            position: 0,
            kind: 'classify',
            status: 'pending',
            attempts: 0,
          ),
        );

    await database.delete(database.words).go();

    expect(await database.select(database.pipelineRuns).get(), isEmpty);
    expect(await database.select(database.pipelineSteps).get(), isEmpty);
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
}
