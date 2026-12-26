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

final class WordsFilterChosen extends WordsEvent {
  const WordsFilterChosen(this.categoryId);

  final String? categoryId;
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
    this.filter,
    this.pause,
    this.duplicate,
  });

  final List<SavedWord> words;
  final List<Category> categories;
  final Map<String, int> wordCounts;
  final int totalCount;
  final Category? filter;
  final StepError? pause;
  final DuplicateNotice? duplicate;

  @override
  bool operator ==(Object other) =>
      other is WordsLoaded &&
      listEquals(other.words, words) &&
      listEquals(other.categories, categories) &&
      mapEquals(other.wordCounts, wordCounts) &&
      other.totalCount == totalCount &&
      other.filter == filter &&
      other.pause == pause &&
      other.duplicate == duplicate;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(words),
    Object.hashAll(categories),
    Object.hashAll(wordCounts.values),
    totalCount,
    filter,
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
    on<WordsFilterChosen>(_onFilterChosen);
  }

  final WordRepository _words;
  final CategoryRepository _categories;
  final WordQueue _queue;

  List<SavedWord>? _allWords;
  List<Category>? _allCategories;
  CategoryAssignments? _assignments;
  String? _filterId;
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

  void _onFilterChosen(WordsFilterChosen event, Emitter<WordsState> emit) {
    _filterId = event.categoryId;
    _emitLoaded(emit);
  }

  void _emitLoaded(Emitter<WordsState> emit) {
    final words = _allWords;
    final categories = _allCategories;
    final assignments = _assignments;
    if (words == null || categories == null || assignments == null) return;
    final filter = categories
        .where((category) => category.id == _filterId)
        .firstOrNull;
    _filterId = filter?.id;
    emit(
      WordsLoaded(
        words: filter == null
            ? words
            : [
                for (final saved in words)
                  if (assignments[saved.word.id]?.contains(filter.id) ?? false)
                    saved,
              ],
        categories: categories,
        wordCounts: {
          for (final category in categories)
            category.id: assignments.wordCount(category.id),
        },
        totalCount: words.length,
        filter: filter,
        pause: _pause,
        duplicate: _duplicate,
      ),
    );
  }
}
