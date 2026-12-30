import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

class ContextRepository {
  const ContextRepository(this._database);

  final AppDatabase _database;

  Future<void> save(SourceContext context) => _database
      .into(_database.contexts)
      .insert(
        ContextRow(
          id: context.id,
          studiedLang: context.studiedLanguage.code,
          nativeLang: context.nativeLanguage.code,
          content: context.text,
          translation: context.translation,
          createdAt: context.createdAt.millisecondsSinceEpoch,
        ),
      );

  Future<SourceContext?> find(String id) async {
    final query = _database.select(_database.contexts)
      ..where((contexts) => contexts.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toContext(row);
  }

  Future<void> saveTranslation(String id, String translation) =>
      (_database.update(_database.contexts)
            ..where((contexts) => contexts.id.equals(id)))
          .write(ContextsCompanion(translation: Value(translation)));

  Future<ContextLink> link({
    required String wordId,
    required String contextId,
    required List<WordSpan> spans,
  }) => _database.transaction(() async {
    final saved = await _findLink(wordId, contextId);
    final link = ContextLink(
      id: saved?.id ?? const Uuid().v4(),
      wordId: wordId,
      contextId: contextId,
      spans: mergeSpans([...?saved?.spans, ...spans]),
      groupIndex: saved?.groupIndex,
      senseIndex: saved?.senseIndex,
      matched: saved?.matched ?? false,
    );
    await _database
        .into(_database.wordContexts)
        .insertOnConflictUpdate(_toRow(link));
    return link;
  });

  Future<WordContext?> findByLink(String linkId) async {
    final query = _joined()..where(_database.wordContexts.id.equals(linkId));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toWordContext(row);
  }

  Future<List<WordContext>> findByWord(String wordId) async =>
      (await _byWord(wordId).get()).map(_toWordContext).toList();

  Stream<List<WordContext>> watchByWord(String wordId) =>
      _byWord(wordId).watch().map((rows) => rows.map(_toWordContext).toList());

  Future<void> saveMatch(String linkId, {int? groupIndex, int? senseIndex}) =>
      (_database.update(
        _database.wordContexts,
      )..where((links) => links.id.equals(linkId))).write(
        WordContextsCompanion(
          groupIndex: Value(groupIndex),
          senseIndex: Value(senseIndex),
          matched: const Value(true),
        ),
      );

  Future<List<ContextLink>> moveLinks({
    required String from,
    required String to,
  }) => _database.transaction(() async {
    final moved = <ContextLink>[];
    for (final WordContext(link: source) in await findByWord(from)) {
      await (_database.delete(
        _database.wordContexts,
      )..where((links) => links.id.equals(source.id))).go();
      moved.add(
        await link(
          wordId: to,
          contextId: source.contextId,
          spans: source.spans,
        ),
      );
    }
    return moved;
  });

  Future<ContextLink?> _findLink(String wordId, String contextId) async {
    final query = _database.select(_database.wordContexts)
      ..where(
        (links) =>
            links.wordId.equals(wordId) & links.contextId.equals(contextId),
      );
    final row = await query.getSingleOrNull();
    return row == null ? null : _toLink(row);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() =>
      _database.select(_database.wordContexts).join([
        innerJoin(
          _database.contexts,
          _database.contexts.id.equalsExp(_database.wordContexts.contextId),
        ),
      ]);

  JoinedSelectStatement<HasResultSet, dynamic> _byWord(String wordId) =>
      _joined()
        ..where(_database.wordContexts.wordId.equals(wordId))
        ..orderBy([
          OrderingTerm.desc(_database.contexts.createdAt),
          OrderingTerm.desc(_database.contexts.rowId),
        ]);

  WordContext _toWordContext(TypedResult row) => WordContext(
    context: _toContext(row.readTable(_database.contexts)),
    link: _toLink(row.readTable(_database.wordContexts)),
  );

  SourceContext _toContext(ContextRow row) => SourceContext(
    id: row.id,
    studiedLanguage: Language.fromCode(row.studiedLang),
    nativeLanguage: Language.fromCode(row.nativeLang),
    text: row.content,
    translation: row.translation,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  );

  ContextLink _toLink(WordContextRow row) => ContextLink(
    id: row.id,
    wordId: row.wordId,
    contextId: row.contextId,
    spans: [
      for (final span in jsonDecode(row.rangesJson) as List<dynamic>)
        WordSpan.fromJson(span as List<dynamic>),
    ],
    groupIndex: row.groupIndex,
    senseIndex: row.senseIndex,
    matched: row.matched,
  );

  WordContextRow _toRow(ContextLink link) => WordContextRow(
    id: link.id,
    wordId: link.wordId,
    contextId: link.contextId,
    rangesJson: jsonEncode([for (final span in link.spans) span.toJson()]),
    groupIndex: link.groupIndex,
    senseIndex: link.senseIndex,
    matched: link.matched,
  );
}
