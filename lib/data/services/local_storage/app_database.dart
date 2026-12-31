import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lexicon/data/models/category_tables.dart';
import 'package:lexicon/data/models/context_tables.dart';
import 'package:lexicon/data/models/pipeline_tables.dart';
import 'package:lexicon/data/models/practice_tables.dart';
import 'package:lexicon/data/models/words_table.dart';
import 'package:lexicon/utils/search_key.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Words,
    PipelineRuns,
    PipelineSteps,
    Categories,
    WordCategories,
    Contexts,
    WordContexts,
    WordProgressEntries,
    ReviewEvents,
    PracticeSchedules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(LazyDatabase(_openFile));

  @override
  int get schemaVersion => 11;

  static const _oldestKeptVersion = 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => from < _oldestKeptVersion
        ? _recreate(migrator)
        : _upgrade(migrator, from),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _upgrade(Migrator migrator, int from) async {
    if (from < 8) await _addContexts(migrator);
    if (from < 9) await _addPractice(migrator);
    if (from == 9) await _addReminderRange(migrator);
    if (from < 11) await _addSearchKey(migrator);
  }

  Future<void> _addPractice(Migrator migrator) async {
    await migrator.createTable(wordProgressEntries);
    await migrator.createTable(reviewEvents);
    await migrator.createTable(practiceSchedules);
  }

  Future<void> _addReminderRange(Migrator migrator) async {
    await migrator.addColumn(
      practiceSchedules,
      practiceSchedules.reminderToMinutes,
    );
    await migrator.addColumn(
      practiceSchedules,
      practiceSchedules.reminderCount,
    );
  }

  Future<void> _addContexts(Migrator migrator) async {
    await migrator.createTable(contexts);
    await migrator.createTable(wordContexts);
  }

  Future<void> _addSearchKey(Migrator migrator) async {
    await migrator.addColumn(words, words.searchKey);
    final query = selectOnly(
      words,
    )..addColumns([words.id, words.lemma, words.enteredWord, words.groupsJson]);
    for (final row in await query.get()) {
      final key = searchKey([
        row.read(words.lemma),
        row.read(words.enteredWord),
        ..._translationsIn(row.read(words.groupsJson)),
      ]);
      await (update(words)
            ..where((word) => word.id.equals(row.read(words.id)!)))
          .write(WordsCompanion(searchKey: Value(key)));
    }
  }

  Iterable<String> _translationsIn(String? groupsJson) sync* {
    for (final group in jsonDecode(groupsJson ?? '[]') as List<dynamic>) {
      final senses =
          (group as Map<String, dynamic>)['senses'] as List<dynamic>?;
      for (final sense in senses ?? const []) {
        final translations =
            (sense as Map<String, dynamic>)['translations'] as List<dynamic>?;
        yield* (translations ?? const []).cast<String>();
      }
    }
  }

  Future<void> _recreate(Migrator migrator) async {
    final dependentsFirst = <TableInfo<Table, dynamic>>[
      practiceSchedules,
      reviewEvents,
      wordProgressEntries,
      wordContexts,
      contexts,
      wordCategories,
      categories,
      pipelineSteps,
      pipelineRuns,
      words,
    ];
    for (final table in dependentsFirst) {
      await migrator.deleteTable(table.actualTableName);
    }
    await migrator.createAll();
  }

  static Future<QueryExecutor> _openFile() async {
    final directory = await getApplicationSupportDirectory();
    return NativeDatabase.createInBackground(
      File.fromUri(directory.uri.resolve('lexicon.sqlite')),
    );
  }
}
