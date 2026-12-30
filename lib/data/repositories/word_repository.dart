import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_cursor.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/utils/search_key.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/data/repositories/orphan_contexts.dart';
import 'package:lexicon/data/repositories/run_rows.dart';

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
    await deleteOrphanContexts(_database);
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

  Future<List<Word>> findByLanguage(Language language) async {
    final query = _database.select(_database.words)
      ..where((words) => words.studiedLang.equals(language.code));
    return (await query.get()).map(_toWord).toList();
  }

  Future<String?> findIdByInput(
    String input, {
    required Language language,
    String? excludingId,
  }) async {
    final key = lookupKey(input);
    final query = _database.select(_database.words)
      ..where(
        (words) =>
            words.studiedLang.equals(language.code) &
            (words.lemmaKey.equals(key) | words.enteredKey.equals(key)) &
            words.id.equals(excludingId ?? '').not(),
      )
      ..orderBy([(words) => OrderingTerm.desc(words.lemmaKey.equals(key))])
      ..limit(1);
    return (await query.getSingleOrNull())?.id;
  }

  Future<String?> findIdByLemma(
    String lemma, {
    required Language language,
    required String excludingId,
  }) async {
    final query = _database.select(_database.words)
      ..where(
        (words) =>
            words.studiedLang.equals(language.code) &
            words.lemmaKey.equals(lookupKey(lemma)) &
            words.id.equals(excludingId).not(),
      );
    return (await query.getSingleOrNull())?.id;
  }

  Stream<List<SavedWord>> watchNewestFirst({
    required Language language,
    WordCursor? until,
    Set<String> categoryIds = const {},
    bool matchEvery = false,
    String query = '',
  }) {
    final select = _savedWords()
      ..where(_matches(language, categoryIds, matchEvery, query))
      ..orderBy(_newestFirst);
    if (until != null) select.where(_isOlder(until).not());
    return select.watch().map((rows) => rows.map(_toSavedWord).toList());
  }

  Future<WordCursor?> findPageEnd({
    required Language language,
    required int pageSize,
    WordCursor? after,
    Set<String> categoryIds = const {},
    bool matchEvery = false,
    String query = '',
  }) async {
    final words = _database.words;
    final select = _database.selectOnly(words)
      ..addColumns([words.createdAt, words.rowId])
      ..where(_matches(language, categoryIds, matchEvery, query))
      ..orderBy(_newestFirst)
      ..limit(1, offset: pageSize - 1);
    if (after != null) select.where(_isOlder(after));
    final row = await select.getSingleOrNull();
    return row == null
        ? null
        : WordCursor(
            createdAt: row.read(words.createdAt)!,
            rowId: row.read(words.rowId)!,
          );
  }

  Stream<int> watchCount(Language language) =>
      watchMatchingCount(language: language);

  Stream<int> watchMatchingCount({
    required Language language,
    Set<String> categoryIds = const {},
    bool matchEvery = false,
    String query = '',
  }) {
    final count = _database.words.id.count();
    final select = _database.selectOnly(_database.words)
      ..addColumns([count])
      ..where(_matches(language, categoryIds, matchEvery, query));
    return select.watchSingle().map((row) => row.read(count)!);
  }

  List<OrderingTerm> get _newestFirst => [
    OrderingTerm.desc(_database.words.createdAt),
    OrderingTerm.desc(_database.words.rowId),
  ];

  Expression<bool> _matches(
    Language language,
    Set<String> categoryIds,
    bool matchEvery,
    String query,
  ) {
    final text = foldForSearch(query.trim());
    return Expression.and([
      _isIn(language),
      if (categoryIds.isNotEmpty)
        matchEvery ? _isInEvery(categoryIds) : _isInAny(categoryIds),
      if (text.isNotEmpty) _contains(text),
    ]);
  }

  Expression<bool> _isIn(Language language) =>
      _database.words.studiedLang.equals(language.code);

  Expression<bool> _contains(String text) => FunctionCallExpression<int>(
    'instr',
    [_database.words.searchKey, Variable.withString(text)],
  ).isBiggerThanValue(0);

  Expression<bool> _isInAny(Set<String> categoryIds) {
    final assignments = _database.wordCategories;
    return _database.words.id.isInQuery(
      _database.selectOnly(assignments)
        ..addColumns([assignments.wordId])
        ..where(assignments.categoryId.isIn(categoryIds)),
    );
  }

  Expression<bool> _isInEvery(Set<String> categoryIds) => Expression.and([
    for (final id in categoryIds) _isInAny({id}),
  ]);

  Expression<bool> _isOlder(WordCursor cursor) {
    final words = _database.words;
    return words.createdAt.isSmallerThanValue(cursor.createdAt) |
        (words.createdAt.equals(cursor.createdAt) &
            words.rowId.isSmallerThanValue(cursor.rowId));
  }

  Stream<SavedWord?> watchWord(String id, {String pipeline = enrichPipeline}) {
    final query = _savedWords(pipeline)..where(_database.words.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toSavedWord(row),
    );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _savedWords([
    String pipeline = enrichPipeline,
  ]) => _database.select(_database.words).join([
    leftOuterJoin(
      _database.pipelineRuns,
      _database.pipelineRuns.subjectId.equalsExp(_database.words.id) &
          _database.pipelineRuns.subjectType.equals(wordSubjectType) &
          _database.pipelineRuns.type.equals(pipeline),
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
    lemmaKey: word.lemma == null ? null : lookupKey(word.lemma!),
    enteredKey: lookupKey(word.enteredWord),
    studiedLang: word.studiedLanguage.code,
    nativeLang: word.nativeLanguage.code,
    groupsJson: word.groups.isEmpty
        ? null
        : jsonEncode([for (final group in word.groups) group.toJson()]),
    variantsJson: word.variants.isEmpty
        ? null
        : jsonEncode([for (final variant in word.variants) variant.toJson()]),
    modelId: word.modelId,
    createdAt: word.createdAt.millisecondsSinceEpoch,
    searchKey: searchKey([word.lemma, word.enteredWord, ...word.translations]),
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
    variants: [
      for (final variant
          in jsonDecode(row.variantsJson ?? '[]') as List<dynamic>)
        WordVariant.fromJson(variant as Map<String, dynamic>),
    ],
    modelId: row.modelId,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  );
}
