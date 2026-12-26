import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/language.dart';
import '../../domain/models/word.dart';
import '../../domain/models/word_cursor.dart';
import '../../domain/models/word_group.dart';
import '../services/local_storage/app_database.dart';
import 'run_rows.dart';

class WordRepository {
  const WordRepository(this._database);

  final AppDatabase _database;

  Future<void> delete(String id) => _database.transaction(() async {
    await (_database.delete(_database.pipelineRuns)..where(
          (runs) =>
              runs.subjectType.equals(wordSubjectType) &
              runs.subjectId.equals(id),
        ))
        .go();
    await (_database.delete(
      _database.words,
    )..where((words) => words.id.equals(id))).go();
  });

  Future<void> insertWord(Word word) =>
      _database.into(_database.words).insert(_wordRow(word));

  Future<void> updateWord(Word word) =>
      _database.update(_database.words).replace(_wordRow(word));

  Future<Word?> findWord(String id) async {
    final query = _database.select(_database.words)
      ..where((words) => words.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toWord(row);
  }

  Future<String?> findIdByInput(String input, {String? excludingId}) async {
    final key = input.toLowerCase();
    final query = _database.select(_database.words)
      ..where(
        (words) =>
            (words.lemmaKey.equals(key) |
                words.enteredWord.lower().equals(key)) &
            words.id.equals(excludingId ?? '').not(),
      )
      ..orderBy([(words) => OrderingTerm.desc(words.lemmaKey.equals(key))])
      ..limit(1);
    return (await query.getSingleOrNull())?.id;
  }

  Future<String?> findIdByLemma(
    String lemma, {
    required String excludingId,
  }) async {
    final query = _database.select(_database.words)
      ..where(
        (words) =>
            words.lemmaKey.equals(lemma.toLowerCase()) &
            words.id.equals(excludingId).not(),
      );
    return (await query.getSingleOrNull())?.id;
  }

  Stream<List<SavedWord>> watchNewestFirst({
    WordCursor? until,
    Set<String> categoryIds = const {},
  }) {
    final query = _savedWords()..orderBy(_newestFirst);
    if (categoryIds.isNotEmpty) query.where(_isInAny(categoryIds));
    if (until != null) query.where(_isOlder(until).not());
    return query.watch().map((rows) => rows.map(_toSavedWord).toList());
  }

  Future<WordCursor?> findPageEnd({
    required int pageSize,
    WordCursor? after,
    Set<String> categoryIds = const {},
  }) async {
    final words = _database.words;
    final query = _database.selectOnly(words)
      ..addColumns([words.createdAt, words.rowId])
      ..orderBy(_newestFirst)
      ..limit(1, offset: pageSize - 1);
    if (categoryIds.isNotEmpty) query.where(_isInAny(categoryIds));
    if (after != null) query.where(_isOlder(after));
    final row = await query.getSingleOrNull();
    return row == null
        ? null
        : WordCursor(
            createdAt: row.read(words.createdAt)!,
            rowId: row.read(words.rowId)!,
          );
  }

  Stream<int> watchCount() {
    final count = _database.words.id.count();
    final query = _database.selectOnly(_database.words)..addColumns([count]);
    return query.watchSingle().map((row) => row.read(count)!);
  }

  List<OrderingTerm> get _newestFirst => [
    OrderingTerm.desc(_database.words.createdAt),
    OrderingTerm.desc(_database.words.rowId),
  ];

  Expression<bool> _isInAny(Set<String> categoryIds) {
    final assignments = _database.wordCategories;
    return _database.words.id.isInQuery(
      _database.selectOnly(assignments)
        ..addColumns([assignments.wordId])
        ..where(assignments.categoryId.isIn(categoryIds)),
    );
  }

  Expression<bool> _isOlder(WordCursor cursor) {
    final words = _database.words;
    return words.createdAt.isSmallerThanValue(cursor.createdAt) |
        (words.createdAt.equals(cursor.createdAt) &
            words.rowId.isSmallerThanValue(cursor.rowId));
  }

  Stream<SavedWord?> watchWord(String id) {
    final query = _savedWords()..where(_database.words.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toSavedWord(row),
    );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _savedWords() =>
      _database.select(_database.words).join([
        leftOuterJoin(
          _database.pipelineRuns,
          _database.pipelineRuns.subjectId.equalsExp(_database.words.id) &
              _database.pipelineRuns.subjectType.equals(wordSubjectType) &
              _database.pipelineRuns.type.equals(enrichPipeline),
        ),
      ]);

  SavedWord _toSavedWord(TypedResult row) {
    final run = row.readTableOrNull(_database.pipelineRuns);
    return SavedWord(
      word: _toWord(row.readTable(_database.words)),
      run: run == null ? null : toRun(run),
    );
  }

  WordRow _wordRow(Word word) => WordRow(
    id: word.id,
    enteredWord: word.enteredWord,
    lemma: word.lemma,
    lemmaKey: word.lemma?.toLowerCase(),
    studiedLang: word.studiedLanguage.code,
    nativeLang: word.nativeLanguage.code,
    groupsJson: word.groups.isEmpty
        ? null
        : jsonEncode([for (final group in word.groups) group.toJson()]),
    modelId: word.modelId,
    createdAt: word.createdAt.millisecondsSinceEpoch,
  );

  Word _toWord(WordRow row) => Word(
    id: row.id,
    enteredWord: row.enteredWord,
    lemma: row.lemma,
    studiedLanguage: Language.fromCode(row.studiedLang),
    nativeLanguage: Language.fromCode(row.nativeLang),
    groups: [
      for (final group in jsonDecode(row.groupsJson ?? '[]') as List<dynamic>)
        WordGroup.fromJson(group as Map<String, dynamic>),
    ],
    modelId: row.modelId,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  );
}
