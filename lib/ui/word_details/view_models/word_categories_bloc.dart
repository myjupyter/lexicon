import 'package:flutter/foundation.dart' show immutable, listEquals, setEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';

sealed class WordCategoriesEvent {
  const WordCategoriesEvent();
}

final class WordCategoriesRequested extends WordCategoriesEvent {
  const WordCategoriesRequested();
}

final class WordCategoryToggled extends WordCategoriesEvent {
  const WordCategoryToggled(this.categoryId, {required this.isAssigned});

  final String categoryId;
  final bool isAssigned;
}

@immutable
class WordCategoriesState {
  const WordCategoriesState({
    this.categories = const [],
    this.assignedIds = const {},
  });

  final List<Category> categories;
  final Set<String> assignedIds;

  List<Category> get assigned => [
    for (final category in categories)
      if (assignedIds.contains(category.id)) category,
  ];

  @override
  bool operator ==(Object other) =>
      other is WordCategoriesState &&
      listEquals(other.categories, categories) &&
      setEquals(other.assignedIds, assignedIds);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(categories),
    Object.hashAllUnordered(assignedIds),
  );
}

class WordCategoriesBloc
    extends Bloc<WordCategoriesEvent, WordCategoriesState> {
  WordCategoriesBloc({
    required this._categories,
    required this._wordId,
    required this.language,
  }) : super(const WordCategoriesState()) {
    on<WordCategoriesRequested>(_onRequested);
    on<WordCategoryToggled>(_onToggled);
  }

  final CategoryRepository _categories;
  final String _wordId;
  final Language language;

  Future<void> _onRequested(
    WordCategoriesRequested event,
    Emitter<WordCategoriesState> emit,
  ) => Future.wait([
    emit.onEach(
      _categories.watchCategories(language),
      onData: (categories) => emit(
        WordCategoriesState(
          categories: categories,
          assignedIds: state.assignedIds,
        ),
      ),
    ),
    emit.onEach(
      _categories.watchAssignments(),
      onData: (assignments) => emit(
        WordCategoriesState(
          categories: state.categories,
          assignedIds: assignments[_wordId] ?? const {},
        ),
      ),
    ),
  ]);

  Future<void> _onToggled(
    WordCategoryToggled event,
    Emitter<WordCategoriesState> emit,
  ) => event.isAssigned
      ? _categories.assign(_wordId, event.categoryId)
      : _categories.unassign(_wordId, event.categoryId);
}
