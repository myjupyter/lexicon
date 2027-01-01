import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

Future<void> saveSenses(
  AppDatabase database,
  String wordId,
  List<WordGroup> groups, {
  required DateTime now,
}) async {
  final unused = {
    for (final row in await _rowsOf(database, [wordId])) row.id: row,
  };
  final keptAfter = <String, int>{};
  for (final group in groups) {
    final senses = group.senses ?? const <WordSense>[];
    keptAfter[group.id] = senses.length;
    final matches = _match(
      senses,
      unused.values.where((row) => row.groupId == group.id).toList(),
    );
    for (final (position, sense) in senses.indexed) {
      final saved = unused.remove(matches[position]);
      final content = SensesCompanion(
        wordId: Value(wordId),
        groupId: Value(group.id),
        partOfSpeech: Value(group.partOfSpeech.code),
        position: Value(position),
        translationsJson: Value(jsonEncode(sense.translations)),
        meaning: Value(sense.meaning),
        grammar: Value(sense.grammar),
        examplesJson: Value(
          jsonEncode([for (final example in sense.examples) example.toJson()]),
        ),
      );
      final updatedAt = Value(now.millisecondsSinceEpoch);
      if (saved == null) {
        await database
            .into(database.senses)
            .insert(
              content.copyWith(
                id: Value(const Uuid().v4()),
                updatedAt: updatedAt,
              ),
            );
      } else if (saved.copyWithCompanion(content) != saved) {
        await _write(
          database,
          saved.id,
          content.copyWith(updatedAt: updatedAt),
        );
      }
    }
  }
  final dropped = <String>[];
  for (final row in unused.values) {
    if (!_isProtected(row)) {
      dropped.add(row.id);
      continue;
    }
    final position = keptAfter[row.groupId] ?? 0;
    keptAfter[row.groupId] = position + 1;
    await _write(database, row.id, SensesCompanion(position: Value(position)));
  }
  await (database.delete(
    database.senses,
  )..where((senses) => senses.id.isIn(dropped))).go();
}

Future<Set<String>> protectedGroupIds(
  AppDatabase database,
  String wordId,
) async => {
  for (final row in await _rowsOf(database, [wordId]))
    if (_isProtected(row)) row.groupId,
};

bool _isProtected(SenseRow row) => row.isLearning || row.dueDay != null;

Future<void> _write(AppDatabase database, String id, SensesCompanion values) =>
    (database.update(
      database.senses,
    )..where((senses) => senses.id.equals(id))).write(values);

Map<int, String> _match(List<WordSense> senses, List<SenseRow> saved) {
  final free = [...saved];
  final matches = <int, String>{};
  void match(bool Function(WordSense sense, SenseRow row) isSame) {
    for (final (position, sense) in senses.indexed) {
      if (matches.containsKey(position)) continue;
      final found = free.indexWhere((row) => isSame(sense, row));
      if (found >= 0) matches[position] = free.removeAt(found).id;
    }
  }

  match((sense, row) => sense.id == row.id);
  match((sense, row) => lookupKey(sense.meaning) == lookupKey(row.meaning));
  match((sense, row) {
    final keys = _translationsOf(row).map(lookupKey).toSet();
    return sense.translations.any((each) => keys.contains(lookupKey(each)));
  });
  return matches;
}

Future<Map<String, List<WordSense>>> loadSenses(
  AppDatabase database,
  Iterable<String> wordIds,
) async {
  final senses = <String, List<WordSense>>{};
  for (final row in await _rowsOf(database, wordIds)) {
    (senses[row.groupId] ??= []).add(
      WordSense(
        id: row.id,
        translations: _translationsOf(row),
        meaning: row.meaning,
        grammar: row.grammar,
        isLearning: row.isLearning,
        progress: toProgress(row),
        examples: [
          for (final example in jsonDecode(row.examplesJson) as List<dynamic>)
            Example.fromJson(example as Map<String, dynamic>),
        ],
      ),
    );
  }
  return senses;
}

SenseProgress? toProgress(SenseRow row) => switch (row.dueDay) {
  final dueDay? => SenseProgress(
    senseId: row.id,
    score: row.score,
    fullStreak: row.fullStreak,
    confirmations: row.confirmations,
    dueDay: dueDay,
    dueDays: {
      for (final MapEntry(:key, :value)
          in (jsonDecode(row.dueDaysJson) as Map<String, dynamic>).entries)
        ExerciseType.values.byName(key): value as int,
    },
    lastScoredDay: row.lastScoredDay,
    learnedAt: switch (row.learnedAt) {
      final millis? => DateTime.fromMillisecondsSinceEpoch(millis),
      null => null,
    },
  ),
  null => null,
};

List<String> _translationsOf(SenseRow row) =>
    (jsonDecode(row.translationsJson) as List<dynamic>).cast<String>();

Future<List<SenseRow>> _rowsOf(
  AppDatabase database,
  Iterable<String> wordIds,
) =>
    (database.select(database.senses)
          ..where((senses) => senses.wordId.isIn(wordIds))
          ..orderBy([(senses) => OrderingTerm.asc(senses.position)]))
        .get();
