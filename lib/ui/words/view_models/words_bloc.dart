import 'package:flutter/foundation.dart' show immutable, listEquals, mapEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/word_queue.dart';

sealed class WordsEvent {
  const WordsEvent();
}

final class WordsRequested extends WordsEvent {
  const WordsRequested();
}

final class WordsFilterToggled extends WordsEvent {
  const WordsFilterToggled(this.categoryId);

  final String categoryId;
}

final class WordsFilterCleared extends WordsEvent {
  const WordsFilterCleared();
}

@immutable
sealed class WordsState {
  const WordsState();
}

final class WordsLoading extends WordsState {
  const WordsLoading();

  @override
  bool operator ==(Object other) => other is WordsLoading;

  @override
  int get hashCode => (WordsLoading).hashCode;
}

class DuplicateNotice {
  const DuplicateNotice(this.lemma);

  final String lemma;
}

final class WordsLoaded extends WordsState {
  const WordsLoaded({
    required this.words,
    this.categories = const [],
    this.wordCounts = const {},
    this.totalCount = 0,
    this.filters = const [],
    this.pause,
    this.duplicate,
  });

  final List<SavedWord> words;
  final List<Category> categories;
  final Map<String, int> wordCounts;
  final int totalCount;
  final List<Category> filters;
  final StepError? pause;
  final DuplicateNotice? duplicate;

  @override
  bool operator ==(Object other) =>
      other is WordsLoaded &&
      listEquals(other.words, words) &&
      listEquals(other.categories, categories) &&
      mapEquals(other.wordCounts, wordCounts) &&
      other.totalCount == totalCount &&
      listEquals(other.filters, filters) &&
      other.pause == pause &&
      other.duplicate == duplicate;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(words),
    Object.hashAll(categories),
    Object.hashAll(wordCounts.values),
    totalCount,
    Object.hashAll(filters),
    pause,
    duplicate,
  );
}

class WordsBloc extends Bloc<WordsEvent, WordsState> {
  WordsBloc({
    required this._words,
    required this._categories,
    required this._queue,
  }) : super(const WordsLoading()) {
    on<WordsRequested>(_onRequested);
    on<WordsFilterToggled>(_onFilterToggled);
    on<WordsFilterCleared>(_onFilterCleared);
  }

  final WordRepository _words;
  final CategoryRepository _categories;
  final WordQueue _queue;

  List<SavedWord>? _allWords;
  List<Category>? _allCategories;
  CategoryAssignments? _assignments;
  Set<String> _filterIds = {};
  StepError? _pause;
  DuplicateNotice? _duplicate;

  Future<void> _onRequested(
    WordsRequested event,
    Emitter<WordsState> emit,
  ) async {
    _pause = _queue.pause;
    await Future.wait([
      emit.onEach(
        _words.watchNewestFirst(),
        onData: (words) {
          _allWords = words;
          _emitLoaded(emit);
        },
      ),
      emit.onEach(
        _categories.watchCategories(),
        onData: (categories) {
          _allCategories = categories;
          _emitLoaded(emit);
        },
      ),
      emit.onEach(
        _categories.watchAssignments(),
        onData: (assignments) {
          _assignments = assignments;
          _emitLoaded(emit);
        },
      ),
      emit.onEach(
        _queue.pauseChanges,
        onData: (pause) {
          _pause = pause;
          _emitLoaded(emit);
        },
      ),
      emit.onEach(
        _queue.duplicates,
        onData: (lemma) {
          _duplicate = DuplicateNotice(lemma);
          _emitLoaded(emit);
        },
      ),
    ]);
  }

  void _onFilterToggled(WordsFilterToggled event, Emitter<WordsState> emit) {
    if (!_filterIds.remove(event.categoryId)) _filterIds.add(event.categoryId);
    _emitLoaded(emit);
  }

  void _onFilterCleared(WordsFilterCleared event, Emitter<WordsState> emit) {
    _filterIds.clear();
    _emitLoaded(emit);
  }

  void _emitLoaded(Emitter<WordsState> emit) {
    final words = _allWords;
    final categories = _allCategories;
    final assignments = _assignments;
    if (words == null || categories == null || assignments == null) return;
    final filters = [
      for (final category in categories)
        if (_filterIds.contains(category.id)) category,
    ];
    _filterIds = {for (final category in filters) category.id};
    emit(
      WordsLoaded(
        words: filters.isEmpty
            ? words
            : [
                for (final saved in words)
                  if (assignments[saved.word.id]?.any(_filterIds.contains) ??
                      false)
                    saved,
              ],
        categories: categories,
        wordCounts: {
          for (final category in categories)
            category.id: assignments.wordCount(category.id),
        },
        totalCount: words.length,
        filters: filters,
        pause: _pause,
        duplicate: _duplicate,
      ),
    );
  }
}
