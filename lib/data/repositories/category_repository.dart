import 'package:drift/drift.dart';

import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/utils/stable_id.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

class CategoryNameTaken implements Exception {
  const CategoryNameTaken();
}

class CategoryRepository {
  CategoryRepository(this._database, {this._now = DateTime.now});

  final AppDatabase _database;
  final DateTime Function() _now;
  final _newIds = <String, String>{};

  /// The id of a category that was renamed after [id] was handed out.
  String currentId(String id) {
    var current = id;
    while (_newIds.containsKey(current)) {
      current = _newIds[current]!;
    }
    return current;
  }

  Stream<List<Category>> watchCategories(Language language) {
    final query = _database.select(_database.categories)
      ..where(
        (categories) =>
            categories.language.equals(language.code) &
            categories.deletedAt.isNull(),
      )
      ..orderBy([
        (categories) => OrderingTerm.asc(categories.createdAt),
        (categories) => OrderingTerm.asc(categories.rowId),
      ]);
    return query.watch().map((rows) => rows.map(_toCategory).toList());
  }

  Stream<CategoryAssignments> watchAssignments() =>
      _database.select(_database.wordCategories).watch().map((rows) {
        final assignments = <String, Set<String>>{};
        for (final row in rows) {
          (assignments[row.wordId] ??= {}).add(row.categoryId);
        }
        return assignments;
      });

  Future<Category> create({
    required Language language,
    required String name,
    String? icon,
  }) => _database.transaction(() async {
    final category = _normalized(
      stableId('category', name, language.code),
      name,
      icon,
    );
    await _ensureNameIsFree(category, language.code);
    final now = _now().millisecondsSinceEpoch;
    await _insert(
      CategoryRow(
        id: category.id,
        name: category.name,
        language: language.code,
        nameKey: _nameKey(category),
        icon: category.icon,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return category;
  });

  /// A new name gives the category a new id: the old one is marked as deleted
  /// and its words move over.
  Future<Category> edit(String id, {required String name, String? icon}) =>
      _database.transaction(() async {
        final saved = await _find(id);
        final category = _normalized(
          stableId('category', name, saved.language),
          name,
          icon,
        );
        await _ensureNameIsFree(category, saved.language, editedId: id);
        final row = saved.copyWith(
          id: category.id,
          name: category.name,
          nameKey: _nameKey(category),
          icon: Value(category.icon),
          updatedAt: _now().millisecondsSinceEpoch,
        );
        if (category.id == id) {
          await _database.update(_database.categories).replace(row);
        } else {
          await _insert(row);
          await (_database.update(_database.wordCategories)
                ..where((links) => links.categoryId.equals(id)))
              .write(WordCategoriesCompanion(categoryId: Value(category.id)));
          await _markDeleted(id);
          _newIds
            ..remove(category.id)
            ..[id] = category.id;
        }
        return category;
      });

  Future<void> delete(String id) => _database.transaction(() async {
    await (_database.delete(
      _database.wordCategories,
    )..where((links) => links.categoryId.equals(id))).go();
    await _markDeleted(id);
  });

  Future<void> assign(String wordId, String categoryId) =>
      _database.transaction(() async {
        final word =
            await (_database.select(_database.words)..where(
                  (words) => words.id.equals(wordId) & words.deletedAt.isNull(),
                ))
                .getSingle();
        if ((await _find(categoryId)).language != word.studiedLang) {
          throw ArgumentError.value(
            categoryId,
            'categoryId',
            'belongs to another language',
          );
        }
        final added = await _database
            .into(_database.wordCategories)
            .insertReturningOrNull(
              WordCategoryRow(wordId: wordId, categoryId: categoryId),
              mode: InsertMode.insertOrIgnore,
            );
        if (added != null) await _touchWord(wordId);
      });

  Future<void> unassign(String wordId, String categoryId) =>
      _database.transaction(() async {
        final removed =
            await (_database.delete(_database.wordCategories)..where(
                  (links) =>
                      links.wordId.equals(wordId) &
                      links.categoryId.equals(categoryId),
                ))
                .go();
        if (removed > 0) await _touchWord(wordId);
      });

  Future<void> _insert(CategoryRow row) async {
    await (_database.delete(_database.categories)..where(
          (categories) =>
              categories.id.equals(row.id) & categories.deletedAt.isNotNull(),
        ))
        .go();
    await _database.into(_database.categories).insert(row);
  }

  Future<void> _markDeleted(String id) {
    final now = _now().millisecondsSinceEpoch;
    return (_database.update(_database.categories)..where(
          (categories) =>
              categories.id.equals(id) & categories.deletedAt.isNull(),
        ))
        .write(
          CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
  }

  Future<void> _touchWord(String wordId) =>
      (_database.update(
        _database.words,
      )..where((words) => words.id.equals(wordId))).write(
        WordsCompanion(updatedAt: Value(_now().millisecondsSinceEpoch)),
      );

  Category _normalized(String id, String name, String? icon) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'is blank');
    }
    final trimmedIcon = icon?.trim() ?? '';
    return Category(
      id: id,
      name: trimmedName,
      icon: trimmedIcon.isEmpty ? null : trimmedIcon,
    );
  }

  String _nameKey(Category category) => lookupKey(category.name);

  Future<CategoryRow> _find(String categoryId) =>
      (_database.select(_database.categories)..where(
            (categories) =>
                categories.id.equals(categoryId) &
                categories.deletedAt.isNull(),
          ))
          .getSingle();

  Future<void> _ensureNameIsFree(
    Category category,
    String languageCode, {
    String? editedId,
  }) async {
    final query = _database.select(_database.categories)
      ..where(
        (categories) =>
            categories.language.equals(languageCode) &
            categories.nameKey.equals(_nameKey(category)) &
            categories.deletedAt.isNull() &
            categories.id.equals(editedId ?? '').not(),
      );
    if (await query.getSingleOrNull() != null) throw const CategoryNameTaken();
  }

  Category _toCategory(CategoryRow row) =>
      Category(id: row.id, name: row.name, icon: row.icon);
}
