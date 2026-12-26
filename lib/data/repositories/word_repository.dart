import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/language.dart';
import '../../domain/models/word_entry.dart';
import '../services/app_database.dart';

class WordRepository {
  const WordRepository(this._database);

  final AppDatabase _database;

  Future<void> insert(WordEntry entry) =>
      _database.into(_database.words).insert(_toRow(entry));

  Future<List<WordEntry>> listNewestFirst() async {
    final query = _database.select(_database.words)
      ..orderBy([
        (words) => OrderingTerm.desc(words.createdAt),
        (words) => OrderingTerm.desc(words.rowId),
      ]);
    return [for (final row in await query.get()) _toEntry(row)];
  }

  Future<WordEntry?> findById(String id) async {
    final query = _database.select(_database.words)
      ..where((words) => words.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toEntry(row);
  }

  Future<WordEntry?> findByLemmaOrEnteredWord(String word) async {
    final key = word.toLowerCase();
    final query = _database.select(_database.words)
      ..where(
        (words) =>
            words.lemmaKey.equals(key) | words.enteredWord.lower().equals(key),
      )
      ..orderBy([(words) => OrderingTerm.desc(words.lemmaKey.equals(key))])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : _toEntry(row);
  }

  Future<void> delete(String id) => (_database.delete(
    _database.words,
  )..where((words) => words.id.equals(id))).go();

  WordRow _toRow(WordEntry entry) => WordRow(
    id: entry.id,
    enteredWord: entry.enteredWord,
    lemma: entry.lemma,
    lemmaKey: entry.lemma.toLowerCase(),
    transcription: entry.transcription,
    studiedLang: entry.studiedLanguage.code,
    nativeLang: entry.nativeLanguage.code,
    sensesJson: jsonEncode([for (final sense in entry.senses) sense.toJson()]),
    modelId: entry.modelId,
    createdAt: entry.createdAt.millisecondsSinceEpoch,
  );

  WordEntry _toEntry(WordRow row) => WordEntry(
    id: row.id,
    enteredWord: row.enteredWord,
    lemma: row.lemma,
    transcription: row.transcription,
    studiedLanguage: Language.fromCode(row.studiedLang),
    nativeLanguage: Language.fromCode(row.nativeLang),
    senses: [
      for (final sense in jsonDecode(row.sensesJson) as List)
        Sense.fromJson(sense as Map<String, dynamic>),
    ],
    modelId: row.modelId,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  );
}
