import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

List<WordGroup> withGroupIds(List<WordGroup> groups) => [
  for (final group in groups)
    group.id.isEmpty ? group.withId(const Uuid().v4()) : group,
];

Future<void> saveSenses(
  AppDatabase database,
  String wordId,
  List<WordGroup> groups, {
  required DateTime now,
}) async {
  final unused = {
    for (final row in await _rowsOf(database, [wordId])) row.id: row,
  };
  for (final group in groups) {
    final senses = group.senses ?? const <WordSense>[];
    final matches = _match(
      senses,
      unused.values.where((row) => row.groupId == group.id).toList(),
    );
    for (final (position, sense) in senses.indexed) {
      final saved = unused.remove(matches[position]);
      final row = SenseRow(
        id: saved?.id ?? (sense.id.isEmpty ? const Uuid().v4() : sense.id),
        wordId: wordId,
        groupId: group.id,
        partOfSpeech: group.partOfSpeech.code,
        position: position,
        translationsJson: jsonEncode(sense.translations),
        meaning: sense.meaning,
        grammar: sense.grammar,
        examplesJson: jsonEncode([
          for (final example in sense.examples) example.toJson(),
        ]),
        updatedAt: saved?.updatedAt ?? now.millisecondsSinceEpoch,
      );
      if (saved == null) {
        await database.into(database.senses).insert(row);
      } else if (row != saved) {
        await database
            .update(database.senses)
            .replace(row.copyWith(updatedAt: now.millisecondsSinceEpoch));
      }
    }
  }
  await (database.delete(
    database.senses,
  )..where((senses) => senses.id.isIn(unused.keys))).go();
}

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
        examples: [
          for (final example in jsonDecode(row.examplesJson) as List<dynamic>)
            Example.fromJson(example as Map<String, dynamic>),
        ],
      ),
    );
  }
  return senses;
}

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
