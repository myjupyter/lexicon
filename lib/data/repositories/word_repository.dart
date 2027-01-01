import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_cursor.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/utils/search_key.dart';
import 'package:lexicon/utils/stable_id.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/data/repositories/orphan_contexts.dart';
import 'package:lexicon/data/repositories/run_rows.dart';
import 'package:lexicon/data/repositories/sense_rows.dart';

class WordRepository {
  WordRepository(this._database, {this._now = DateTime.now});

  final AppDatabase _database;
  final DateTime Function() _now;
  final _newIds = <String, String>{};

  /// The id of a word that got its stable id after [id] was handed out.
  String currentId(String id) => _newIds[id] ?? id;

  /// A ready word stays as a mark of the deletion. A word without a lemma
  /// is known to this device only, so it is removed.
  Future<void> delete(String id) => _database.transaction(() async {
    await (_database.delete(_database.pipelineRuns)..where(
          (runs) =>
              runs.subjectType.equals(wordSubjectType) &
              runs.subjectId.equals(id),
        ))
        .go();
    await (_database.delete(
      _database.wordContexts,
    )..where((links) => links.wordId.equals(id))).go();
    await (_database.delete(
      _database.senses,
    )..where((senses) => senses.wordId.equals(id))).go();
    await (_database.delete(
      _database.wordCategories,
    )..where((links) => links.wordId.equals(id))).go();
    await (_database.delete(_database.words)
          ..where((words) => words.id.equals(id) & words.isReady.equals(false)))
        .go();
    final now = _now().millisecondsSinceEpoch;
    await (_database.update(
      _database.words,
    )..where((words) => words.id.equals(id) & words.deletedAt.isNull())).write(
      // Without the key the mark does not keep the lemma taken.
      WordsCompanion(
        lemmaKey: const Value(null),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await deleteOrphanContexts(_database);
  });

  Future<void> insertWord(Word word) => _database.transaction(() async {
    final groups = withGroupIds(word.groups);
    await _database
        .into(_database.words)
        .insert(_wordRow(word.copyWith(groups: groups)));
    await saveSenses(_database, word.id, groups, now: _now());
  });

  Future<void> updateWord(Word word) => _database.transaction(() async {
    final changed = withGroupIds(word.groups);
    final groups = [...changed, ...await _keptGroups(word.id, changed)];
    final isSaved = await _database
        .update(_database.words)
        .replace(_wordRow(word.copyWith(groups: groups)));
    if (!isSaved) return;
    await saveSenses(_database, word.id, groups, now: _now());
    await _indexSenses(word);
  });

  Future<void> setLearning(
    String wordId,
    Iterable<String> senseIds, {
    required bool isLearning,
  }) => _database.transaction(() async {
    if (!isLearning && !await _keepsAMark(wordId, senseIds)) return;
    final now = _now().millisecondsSinceEpoch;
    await (_database.update(_database.senses)..where(
          (senses) => senses.wordId.equals(wordId) & senses.id.isIn(senseIds),
        ))
        .write(
          SensesCompanion(isLearning: Value(isLearning), updatedAt: Value(now)),
        );
    await (_database.update(_database.words)
          ..where((words) => words.id.equals(wordId)))
        .write(WordsCompanion(updatedAt: Value(now)));
  });

  Future<bool> _keepsAMark(String wordId, Iterable<String> unmarked) async {
    final query = _database.select(_database.senses)
      ..where(
        (senses) =>
            senses.wordId.equals(wordId) &
            senses.isLearning &
            senses.id.isNotIn(unmarked),
      )
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  Future<List<WordGroup>> _keptGroups(
    String wordId,
    List<WordGroup> changed,
  ) async {
    final row = await (_database.select(
      _database.words,
    )..where((words) => words.id.equals(wordId))).getSingleOrNull();
    final kept = await protectedGroupIds(_database, wordId)
      ..removeAll(changed.map((group) => group.id));
    return [
      for (final json in jsonDecode(row?.groupsJson ?? '[]') as List<dynamic>)
        if (kept.contains((json as Map<String, dynamic>)['id']))
          WordGroup.fromJson(json),
    ];
  }

  /// The table may hold senses that [word] no longer lists, so the search key
  /// is built from the table.
  Future<void> _indexSenses(Word word) async {
    final senses = await loadSenses(_database, [word.id]);
    await (_database.update(
      _database.words,
    )..where((words) => words.id.equals(word.id))).write(
      WordsCompanion(
        searchKey: Value(
          searchKey([
            word.lemma,
            word.enteredWord,
            for (final group in senses.values)
              for (final sense in group) ...sense.translations,
          ]),
        ),
      ),
    );
  }

  Future<void> markFilled(String id) async {
    await (_database.update(_database.words)
          ..where((words) => words.id.equals(id)))
        .write(WordsCompanion.custom(filledBy: _database.words.modelId));
  }

  /// Gives a word its stable id. To be called when no step of the word is
  /// left: until then its runs and screens rely on the id it was added with.
  Future<void> markReady(String id) => _database.transaction(() async {
    final query = _database.select(_database.words)
      ..where((words) => words.id.equals(id) & words.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    final lemma = row?.lemma;
    if (row == null || lemma == null || row.isReady) return;
    final ready = row.copyWith(
      id: stableId('word', lemma, row.studiedLang),
      isReady: true,
      updatedAt: _now().millisecondsSinceEpoch,
    );
    await _changeId(from: id, to: ready);
  });

  Future<void> _forgetDeletion(String id) => (_database.delete(
    _database.words,
  )..where((words) => words.id.equals(id) & words.deletedAt.isNotNull())).go();

  Future<void> _changeId({required String from, required WordRow to}) async {
    await _forgetDeletion(to.id);
    // The old row would hold the lemma key, which is unique.
    await (_database.update(_database.words)
          ..where((words) => words.id.equals(from)))
        .write(const WordsCompanion(lemmaKey: Value(null)));
    await _database.into(_database.words).insert(to);
    await (_database.update(_database.senses)
          ..where((senses) => senses.wordId.equals(from)))
        .write(SensesCompanion(wordId: Value(to.id)));
    await (_database.update(_database.wordContexts)
          ..where((links) => links.wordId.equals(from)))
        .write(WordContextsCompanion(wordId: Value(to.id)));
    await (_database.update(_database.wordCategories)
          ..where((links) => links.wordId.equals(from)))
        .write(WordCategoriesCompanion(wordId: Value(to.id)));
    await (_database.update(_database.pipelineRuns)..where(
          (runs) =>
              runs.subjectType.equals(wordSubjectType) &
              runs.subjectId.equals(from),
        ))
        .write(PipelineRunsCompanion(subjectId: Value(to.id)));
    await (_database.delete(
      _database.words,
    )..where((words) => words.id.equals(from))).go();
    _newIds[from] = to.id;
  }

  Future<Word?> findWord(String id) async {
    final query = _database.select(_database.words)
      ..where((words) => words.id.equals(id) & words.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _toWord(row, await loadSenses(_database, [id]));
  }

  Future<List<Word>> findByLanguage(Language language) async {
    final query = _database.select(_database.words)
      ..where(
        (words) =>
            words.studiedLang.equals(language.code) & words.deletedAt.isNull(),
      );
    final rows = await query.get();
    final senses = await loadSenses(_database, [
      for (final row in rows) row.id,
    ]);
    return [for (final row in rows) _toWord(row, senses)];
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
            words.deletedAt.isNull() &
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
            words.deletedAt.isNull() &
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
    return select.watch().asyncMap(_toSavedWords);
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
      _database.words.deletedAt.isNull(),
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
    final query = _savedWords(pipeline)
      ..where(
        _database.words.id.equals(id) & _database.words.deletedAt.isNull(),
      );
    return query.watchSingleOrNull().asyncMap(
      (row) async => row == null ? null : (await _toSavedWords([row])).single,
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

  Future<List<SavedWord>> _toSavedWords(List<TypedResult> rows) async {
    final senses = await loadSenses(_database, [
      for (final row in rows) row.readTable(_database.words).id,
    ]);
    return [
      for (final row in rows)
        SavedWord(
          word: _toWord(row.readTable(_database.words), senses),
          run: switch (row.readTableOrNull(_database.pipelineRuns)) {
            final run? => toRun(run),
            null => null,
          },
        ),
    ];
  }

  WordRow _wordRow(Word word) => WordRow(
    id: word.id,
    isReady: switch (word.lemma) {
      final lemma? =>
        word.id == stableId('word', lemma, word.studiedLanguage.code),
      null => false,
    },
    updatedAt: _now().millisecondsSinceEpoch,
    enteredWord: word.enteredWord,
    lemma: word.lemma,
    lemmaKey: word.lemma == null ? null : lookupKey(word.lemma!),
    enteredKey: lookupKey(word.enteredWord),
    studiedLang: word.studiedLanguage.code,
    nativeLang: word.nativeLanguage.code,
    groupsJson: word.groups.isEmpty
        ? null
        : jsonEncode([
            for (final group in word.groups) group.toJson()..remove('senses'),
          ]),
    variantsJson: word.variants.isEmpty
        ? null
        : jsonEncode([for (final variant in word.variants) variant.toJson()]),
    modelId: word.modelId,
    filledBy: word.filledBy,
    createdAt: word.createdAt.millisecondsSinceEpoch,
    searchKey: searchKey([word.lemma, word.enteredWord, ...word.translations]),
  );

  WordGroup _toGroup(
    Map<String, dynamic> json,
    Map<String, List<WordSense>> senses,
  ) {
    final group = WordGroup.fromJson(json);
    final saved = senses[group.id];
    return saved == null ? group : group.withSenses(saved);
  }

  Word _toWord(WordRow row, Map<String, List<WordSense>> senses) => Word(
    id: row.id,
    enteredWord: row.enteredWord,
    lemma: row.lemma,
    studiedLanguage: Language.fromCode(row.studiedLang),
    nativeLanguage: Language.fromCode(row.nativeLang),
    groups: [
      for (final group in jsonDecode(row.groupsJson ?? '[]') as List<dynamic>)
        _toGroup(group as Map<String, dynamic>, senses),
    ],
    variants: [
      for (final variant
          in jsonDecode(row.variantsJson ?? '[]') as List<dynamic>)
        WordVariant.fromJson(variant as Map<String, dynamic>),
    ],
    modelId: row.modelId,
    filledBy: row.filledBy,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  );
}
