import 'package:drift/drift.dart' hide isNotNull, isNull;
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

const versionFivePipelineRuns = '''
CREATE TABLE pipeline_runs (
  id TEXT NOT NULL,
  subject_type TEXT NOT NULL,
  subject_id TEXT NOT NULL,
  type TEXT NOT NULL,
  status TEXT NOT NULL,
  error_code TEXT NULL,
  suggestion TEXT NULL,
  lane TEXT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id),
  UNIQUE (subject_type, subject_id, type)
)''';

const versionSevenWords = '''
CREATE TABLE words (
  id TEXT NOT NULL,
  entered_word TEXT NOT NULL,
  lemma TEXT NULL,
  lemma_key TEXT NULL,
  entered_key TEXT NOT NULL,
  studied_lang TEXT NOT NULL,
  native_lang TEXT NOT NULL,
  groups_json TEXT NULL,
  variants_json TEXT NULL,
  model_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id),
  UNIQUE (studied_lang, lemma_key)
)''';

const versionSevenPipelineRuns = '''
CREATE TABLE pipeline_runs (
  id TEXT NOT NULL,
  subject_type TEXT NOT NULL,
  subject_id TEXT NOT NULL,
  type TEXT NOT NULL,
  status TEXT NOT NULL,
  error_code TEXT NULL,
  suggestion TEXT NULL,
  lane TEXT NULL,
  created_at INTEGER NOT NULL,
  priority INTEGER NOT NULL,
  PRIMARY KEY (id),
  UNIQUE (subject_type, subject_id, type)
)''';

const versionSevenCategories = '''
CREATE TABLE categories (
  id TEXT NOT NULL,
  name TEXT NOT NULL,
  language TEXT NOT NULL,
  name_key TEXT NOT NULL,
  icon TEXT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id),
  UNIQUE (language, name_key)
)''';

const versionEightContexts = [
  '''
CREATE TABLE contexts (
  id TEXT NOT NULL,
  studied_lang TEXT NOT NULL,
  native_lang TEXT NOT NULL,
  text TEXT NOT NULL,
  translation TEXT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id)
)''',
  '''
CREATE TABLE word_contexts (
  id TEXT NOT NULL,
  word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  context_id TEXT NOT NULL REFERENCES contexts (id) ON DELETE CASCADE,
  ranges_json TEXT NOT NULL,
  group_index INTEGER NULL,
  sense_index INTEGER NULL,
  matched INTEGER NOT NULL CHECK (matched IN (0, 1)),
  PRIMARY KEY (id),
  UNIQUE (word_id, context_id)
)''',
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
  enteredKey: 'ran',
  studiedLang: 'en',
  nativeLang: 'ru',
  modelId: 'test-model',
  createdAt: 1,
  searchKey: 'ran',
);

const run = RunRow(
  id: 'run',
  subjectType: 'word',
  subjectId: 'id',
  type: 'enrich',
  status: 'pending',
  createdAt: 1,
  priority: 0,
);

const versionFourCategorySchema = [
  '''
CREATE TABLE categories (
  id TEXT NOT NULL,
  name TEXT NOT NULL,
  name_key TEXT NOT NULL UNIQUE,
  icon TEXT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (id)
)''',
  '''
CREATE TABLE word_categories (
  word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES categories (id) ON DELETE CASCADE,
  PRIMARY KEY (word_id, category_id)
)''',
];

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

  Future<void> expectEmptyPracticeTables(AppDatabase database) async {
    expect(await database.select(database.wordProgressEntries).get(), isEmpty);
    expect(await database.select(database.reviewEvents).get(), isEmpty);
    expect(await database.select(database.practiceSchedules).get(), isEmpty);
  }

  Future<void> expectRecreated(AppDatabase database) async {
    expect(await database.select(database.words).get(), isEmpty);
    expect(await database.select(database.pipelineRuns).get(), isEmpty);
    expect(await database.select(database.pipelineSteps).get(), isEmpty);
    expect(await database.select(database.categories).get(), isEmpty);
    expect(await database.select(database.wordCategories).get(), isEmpty);
    expect(await database.select(database.contexts).get(), isEmpty);
    expect(await database.select(database.wordContexts).get(), isEmpty);
    await expectEmptyPracticeTables(database);

    await database.into(database.words).insert(row);
    await database.into(database.pipelineRuns).insert(run);
    await database.into(database.pipelineSteps).insert(step);
    expect(await database.select(database.pipelineRuns).get(), [run]);

    await database.delete(database.pipelineRuns).go();
    expect(await database.select(database.pipelineSteps).get(), isEmpty);
  }

  test('upgrading from version 1 recreates the tables', () async {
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

    await expectRecreated(database);
  });

  test('upgrading from version 4 recreates the tables', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) {
          versionThreeSchema.forEach(raw.execute);
          versionFourCategorySchema.forEach(raw.execute);
          raw
            ..execute(
              "INSERT INTO words VALUES ('id', 'ran', NULL, NULL, "
              "'en', 'ru', NULL, 'test-model', 1)",
            )
            ..execute(
              "INSERT INTO pipeline_runs VALUES "
              "('run', 'word', 'id', 'enrich', 'pending', NULL, NULL, 1)",
            )
            ..execute(
              "INSERT INTO pipeline_steps VALUES "
              "('run', 0, 'classify', NULL, 'pending', NULL, 0, NULL)",
            )
            ..execute(
              "INSERT INTO categories VALUES ('food', 'Food', 'food', NULL, 1)",
            )
            ..execute("INSERT INTO word_categories VALUES ('id', 'food')")
            ..execute('PRAGMA user_version = 4');
        },
      ),
    );

    await expectRecreated(database);
  });

  test('upgrading from version 5 recreates the tables', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(versionTwoSchema[0])
          ..execute(versionFivePipelineRuns)
          ..execute(versionTwoSchema[2])
          ..execute(versionFourCategorySchema[0])
          ..execute(versionFourCategorySchema[1])
          ..execute(
            "INSERT INTO words VALUES ('id', 'ran', NULL, NULL, "
            "'en', 'ru', NULL, 'test-model', 1)",
          )
          ..execute('PRAGMA user_version = 5'),
      ),
    );

    await expectRecreated(database);
  });

  test('upgrading from version 6 recreates the tables', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(versionTwoSchema[0])
          ..execute(versionFivePipelineRuns)
          ..execute(versionTwoSchema[2])
          ..execute(versionFourCategorySchema[0])
          ..execute(versionFourCategorySchema[1])
          ..execute('PRAGMA user_version = 6'),
      ),
    );

    await expectRecreated(database);
  });

  test('upgrading from version 7 keeps words and categories', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute(versionSevenWords)
            ..execute(versionSevenPipelineRuns)
            ..execute(versionTwoSchema[2])
            ..execute(versionSevenCategories)
            ..execute(versionFourCategorySchema[1])
            ..execute(
              "INSERT INTO words VALUES ('id', 'ran', NULL, NULL, 'ran', "
              "'en', 'ru', NULL, NULL, 'test-model', 1)",
            )
            ..execute(
              "INSERT INTO categories VALUES "
              "('food', 'Food', 'en', 'food', NULL, 1)",
            )
            ..execute("INSERT INTO word_categories VALUES ('id', 'food')")
            ..execute('PRAGMA user_version = 7');
        },
      ),
    );

    expect(await database.select(database.words).get(), [row]);
    expect(await database.select(database.categories).get(), hasLength(1));
    expect(await database.select(database.wordCategories).get(), hasLength(1));
    expect(await database.select(database.contexts).get(), isEmpty);
    expect(await database.select(database.wordContexts).get(), isEmpty);
    await expectEmptyPracticeTables(database);
  });

  test('upgrading from version 8 keeps words and texts', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute(versionSevenWords)
            ..execute(versionSevenPipelineRuns)
            ..execute(versionTwoSchema[2])
            ..execute(versionSevenCategories)
            ..execute(versionFourCategorySchema[1]);
          versionEightContexts.forEach(raw.execute);
          raw
            ..execute(
              "INSERT INTO words VALUES ('id', 'ran', NULL, NULL, 'ran', "
              "'en', 'ru', NULL, NULL, 'test-model', 1)",
            )
            ..execute(
              "INSERT INTO contexts VALUES "
              "('text', 'en', 'ru', 'I ran.', NULL, 1)",
            )
            ..execute(
              "INSERT INTO word_contexts VALUES "
              "('link', 'id', 'text', '[[2,5]]', NULL, NULL, 0)",
            )
            ..execute('PRAGMA user_version = 8');
        },
      ),
    );

    expect(await database.select(database.words).get(), [row]);
    expect(await database.select(database.contexts).get(), hasLength(1));
    expect(await database.select(database.wordContexts).get(), hasLength(1));
    await expectEmptyPracticeTables(database);
  });

  test('upgrading from version 9 keeps a reminder once a day', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(versionSevenWords)
          ..execute(
            'CREATE TABLE practice_schedules ('
            'exercise_type TEXT NOT NULL, studied_lang TEXT NOT NULL, '
            'weekdays INTEGER NOT NULL, batch_size INTEGER NOT NULL, '
            'reminder_enabled INTEGER NOT NULL, '
            'reminder_minutes INTEGER NOT NULL, '
            'check_learned_days INTEGER NULL, '
            'PRIMARY KEY (exercise_type, studied_lang))',
          )
          ..execute(
            "INSERT INTO practice_schedules VALUES "
            "('cards', 'en', 127, 10, 1, 480, NULL)",
          )
          ..execute('PRAGMA user_version = 9'),
      ),
    );

    final schedule = await database
        .select(database.practiceSchedules)
        .getSingle();

    expect(schedule.reminderFromMinutes, 480);
    expect(schedule.reminderCount, 1);
  });

  test('upgrading from version 10 makes words searchable', () async {
    final database = open(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(versionSevenWords)
          ..execute(
            "INSERT INTO words VALUES ('id', 'ran', 'run', 'run', 'ran', "
            "'en', 'ru', "
            """'[{"senses":[{"translations":["Бежать"],"meaning":"быстро"}]},{}]', """
            "NULL, 'test-model', 1)",
          )
          ..execute('PRAGMA user_version = 10'),
      ),
    );

    final found = await (database.select(
      database.words,
    )..where((words) => words.searchKey.contains('бежать'))).getSingle();

    expect(found.searchKey, 'run\nran\nбежать');
  });

  test('stores the variants of a word', () async {
    final database = open(NativeDatabase.memory());
    final stored = row.copyWith(variantsJson: const Value('[]'));

    await database.into(database.words).insert(stored);

    expect(await database.select(database.words).get(), [stored]);
  });
}
