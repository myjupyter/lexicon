import 'package:flutter/foundation.dart' show immutable, listEquals, mapEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';

sealed class CategoriesEvent {
  const CategoriesEvent();
}

final class CategoriesRequested extends CategoriesEvent {
  const CategoriesRequested();
}

final class CategoryDeletionConfirmed extends CategoriesEvent {
  const CategoryDeletionConfirmed(this.categoryId);

  final String categoryId;
}

@immutable
sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();

  @override
  bool operator ==(Object other) => other is CategoriesLoading;

  @override
  int get hashCode => (CategoriesLoading).hashCode;
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded({required this.categories, required this.wordCounts});

  final List<Category> categories;
  final Map<String, int> wordCounts;

  @override
  bool operator ==(Object other) =>
      other is CategoriesLoaded &&
      listEquals(other.categories, categories) &&
      mapEquals(other.wordCounts, wordCounts);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(categories),
    Object.hashAll(wordCounts.values),
  );
}

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc(this._categories, {required this.language})
    : super(const CategoriesLoading()) {
    on<CategoriesRequested>(_onRequested);
    on<CategoryDeletionConfirmed>(
      (event, emit) => _categories.delete(event.categoryId),
    );
  }

  final CategoryRepository _categories;
  final Language language;

  Future<void> _onRequested(
    CategoriesRequested event,
    Emitter<CategoriesState> emit,
  ) async {
    List<Category>? categories;
    CategoryAssignments? assignments;
    void emitLoaded() {
      if ((categories, assignments) case (
        final categories?,
        final assignments?,
      )) {
        emit(
          CategoriesLoaded(
            categories: categories,
            wordCounts: {
              for (final category in categories)
                category.id: assignments.wordCount(category.id),
            },
          ),
        );
      }
    }

    await Future.wait([
      emit.onEach(
        _categories.watchCategories(language),
        onData: (latest) {
          categories = latest;
          emitLoaded();
        },
      ),
      emit.onEach(
        _categories.watchAssignments(),
        onData: (latest) {
          assignments = latest;
          emitLoaded();
        },
      ),
    ]);
  }
}
