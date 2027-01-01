import 'dart:async';

import 'package:flutter/foundation.dart'
    show immutable, listEquals, mapEquals, setEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_cursor.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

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

final class WordsFilterApplied extends WordsEvent {
  const WordsFilterApplied(this.categoryIds);

  final Set<String> categoryIds;
}

final class WordsAllShown extends WordsEvent {
  const WordsAllShown();
}

final class WordsMatchModeChanged extends WordsEvent {
  const WordsMatchModeChanged({required this.matchEvery});

  final bool matchEvery;
}

final class WordsFilterCleared extends WordsEvent {
  const WordsFilterCleared();
}

final class WordsSearchChanged extends WordsEvent {
  const WordsSearchChanged(this.query);

  final String query;
}

final class WordsViewReset extends WordsEvent {
  const WordsViewReset();
}

final class WordsNextPageRequested extends WordsEvent {
  const WordsNextPageRequested();
}

final class WordsPauseRetried extends WordsEvent {
  const WordsPauseRetried();
}

final class _WordsReceived extends WordsEvent {
  const _WordsReceived(this.words, this.generation);

  final List<SavedWord> words;
  final int generation;
}

final class _MatchesCounted extends WordsEvent {
  const _MatchesCounted(this.count, this.generation);

  final int count;
  final int generation;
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
    this.hasMore = false,
    this.tags = const [],
    this.filters = const [],
    this.matchEvery = false,
    this.query = '',
    this.pause,
    this.duplicate,
  });

  final List<SavedWord> words;
  final List<Category> categories;
  final Map<String, int> wordCounts;
  final int totalCount;
  final bool hasMore;
  final List<Category> tags;
  final List<Category> filters;
  final bool matchEvery;
  final String query;
  final StepError? pause;
  final DuplicateNotice? duplicate;

  @override
  bool operator ==(Object other) =>
      other is WordsLoaded &&
      listEquals(other.words, words) &&
      listEquals(other.categories, categories) &&
      mapEquals(other.wordCounts, wordCounts) &&
      other.totalCount == totalCount &&
      other.hasMore == hasMore &&
      listEquals(other.tags, tags) &&
      listEquals(other.filters, filters) &&
      other.matchEvery == matchEvery &&
      other.query == query &&
      other.pause == pause &&
      other.duplicate == duplicate;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(words),
    Object.hashAll(categories),
    Object.hashAll(wordCounts.values),
    totalCount,
    hasMore,
    Object.hashAll(tags),
    Object.hashAll(filters),
    matchEvery,
    query,
    pause,
    duplicate,
  );
}

class WordsBloc extends Bloc<WordsEvent, WordsState> {
  WordsBloc({
    required this.language,
    required this._words,
    required this._categories,
    required this._queue,
    this._pageSize = defaultPageSize,
  }) : super(const WordsLoading()) {
    on<WordsRequested>(_onRequested);
    on<WordsNextPageRequested>(_onNextPageRequested);
    on<WordsFilterToggled>(_onFilterToggled);
    on<WordsFilterApplied>(_onFilterApplied);
    on<WordsAllShown>(_onAllShown);
    on<WordsMatchModeChanged>(_onMatchModeChanged);
    on<WordsFilterCleared>(_onFilterCleared);
    on<WordsSearchChanged>(_onSearchChanged);
    on<WordsViewReset>(_onViewReset);
    on<WordsPauseRetried>((event, emit) => _queue.resume());
    on<_WordsReceived>(_onWordsReceived);
    on<_MatchesCounted>(_onMatchesCounted);
  }

  static const defaultPageSize = 30;

  final Language language;
  final WordRepository _words;
  final CategoryRepository _categories;
  final WordQueue _queue;
  final int _pageSize;

  StreamSubscription<List<SavedWord>>? _pageSubscription;
  StreamSubscription<int>? _countSubscription;
  int _generation = 0;
  bool _isLoadingPage = false;
  WordCursor? _pageEnd;
  List<SavedWord>? _loadedWords;
  List<Category>? _allCategories;
  CategoryAssignments? _assignments;
  int? _totalCount;
  int? _matchingCount;
  Set<String> _tagIds = {};
  Set<String> _filterIds = {};
  bool _matchEvery = false;
  String _query = '';
  StepError? _pause;
  DuplicateNotice? _duplicate;

  @override
  Future<void> close() async {
    _generation++;
    await _pageSubscription?.cancel();
    await _countSubscription?.cancel();
    return super.close();
  }

  Future<void> _onRequested(
    WordsRequested event,
    Emitter<WordsState> emit,
  ) async {
    _pause = _queue.pause;
    await Future.wait([
      _loadFirstPage(),
      emit.onEach(
        _words.watchCount(language),
        onData: (count) {
          _totalCount = count;
          _emitLoaded(emit);
        },
      ),
      emit.onEach(
        _categories.watchCategories(language),
        onData: (categories) {
          _allCategories = categories;
          _dropDeletedFilters(categories);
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

  Future<void> _onNextPageRequested(
    WordsNextPageRequested event,
    Emitter<WordsState> emit,
  ) async {
    final pageEnd = _pageEnd;
    if (_isLoadingPage || pageEnd == null) return;
    await _loadPage(after: pageEnd);
  }

  Future<void> _onFilterToggled(
    WordsFilterToggled event,
    Emitter<WordsState> emit,
  ) {
    _filterIds = {..._filterIds};
    if (!_filterIds.remove(event.categoryId)) _filterIds.add(event.categoryId);
    return _loadFirstPage();
  }

  Future<void> _onFilterApplied(
    WordsFilterApplied event,
    Emitter<WordsState> emit,
  ) async {
    final applied = _renamed(event.categoryIds).intersection({
      for (final category in _allCategories ?? const <Category>[]) category.id,
    });
    if (setEquals(applied, _tagIds)) return;
    final filterIds = {
      ..._filterIds.intersection(applied),
      ...applied.difference(_tagIds),
    };
    _tagIds = applied;
    if (setEquals(filterIds, _filterIds)) return _emitLoaded(emit);
    _filterIds = filterIds;
    await _loadFirstPage();
  }

  Future<void> _onAllShown(
    WordsAllShown event,
    Emitter<WordsState> emit,
  ) async {
    if (_filterIds.isEmpty) return;
    _filterIds = {};
    await _loadFirstPage();
  }

  Future<void> _onMatchModeChanged(
    WordsMatchModeChanged event,
    Emitter<WordsState> emit,
  ) async {
    if (event.matchEvery == _matchEvery) return;
    _matchEvery = event.matchEvery;
    await _loadFirstPage();
  }

  Future<void> _onFilterCleared(
    WordsFilterCleared event,
    Emitter<WordsState> emit,
  ) async {
    _tagIds = {};
    _matchEvery = false;
    if (_filterIds.isEmpty) return _emitLoaded(emit);
    _filterIds = {};
    await _loadFirstPage();
  }

  Future<void> _onSearchChanged(
    WordsSearchChanged event,
    Emitter<WordsState> emit,
  ) async {
    final query = event.query.trim();
    if (query == _query) return;
    _query = query;
    await _loadFirstPage();
  }

  Future<void> _onViewReset(
    WordsViewReset event,
    Emitter<WordsState> emit,
  ) async {
    if (_filterIds.isEmpty && _query.isEmpty) return;
    _filterIds = {};
    _query = '';
    await _loadFirstPage();
  }

  void _dropDeletedFilters(List<Category> categories) {
    final existing = {for (final category in categories) category.id};
    _tagIds = _renamed(_tagIds).intersection(existing);
    final remaining = _renamed(_filterIds).intersection(existing);
    if (setEquals(remaining, _filterIds)) return;
    _filterIds = remaining;
    unawaited(_loadFirstPage());
  }

  Set<String> _renamed(Set<String> ids) => {
    for (final id in ids) _categories.currentId(id),
  };

  Future<void> _loadFirstPage() {
    _generation++;
    _loadedWords = null;
    _watchMatchingCount();
    return _loadPage();
  }

  void _watchMatchingCount() {
    final generation = _generation;
    _matchingCount = null;
    unawaited(_countSubscription?.cancel());
    _countSubscription = _words
        .watchMatchingCount(
          language: language,
          categoryIds: _filterIds,
          matchEvery: _matchEvery,
          query: _query,
        )
        .listen(
          (count) => add(_MatchesCounted(count, generation)),
          onError: addError,
        );
  }

  Future<void> _loadPage({WordCursor? after}) async {
    final generation = _generation;
    final categoryIds = _filterIds;
    final matchEvery = _matchEvery;
    final query = _query;
    _isLoadingPage = true;
    final pageEnd = await _words.findPageEnd(
      language: language,
      pageSize: _pageSize,
      after: after,
      categoryIds: categoryIds,
      matchEvery: matchEvery,
      query: query,
    );
    if (generation != _generation) return;
    _pageEnd = pageEnd;
    unawaited(_pageSubscription?.cancel());
    _pageSubscription = _words
        .watchNewestFirst(
          language: language,
          until: pageEnd,
          categoryIds: categoryIds,
          matchEvery: matchEvery,
          query: query,
        )
        .listen(
          (words) => add(_WordsReceived(words, generation)),
          onError: addError,
        );
  }

  void _onWordsReceived(_WordsReceived event, Emitter<WordsState> emit) {
    if (event.generation != _generation) return;
    _loadedWords = event.words;
    _isLoadingPage = false;
    _emitLoaded(emit);
  }

  void _onMatchesCounted(_MatchesCounted event, Emitter<WordsState> emit) {
    if (event.generation != _generation) return;
    _matchingCount = event.count;
    _emitLoaded(emit);
  }

  void _emitLoaded(Emitter<WordsState> emit) {
    final words = _loadedWords;
    final categories = _allCategories;
    final assignments = _assignments;
    final totalCount = _totalCount;
    final matchingCount = _matchingCount;
    if (words == null ||
        matchingCount == null ||
        categories == null ||
        assignments == null ||
        totalCount == null) {
      return;
    }
    emit(
      WordsLoaded(
        words: words,
        categories: categories,
        wordCounts: {
          for (final category in categories)
            category.id: assignments.wordCount(category.id),
        },
        totalCount: totalCount,
        hasMore: _pageEnd != null && matchingCount > words.length,
        tags: [
          for (final category in categories)
            if (_tagIds.contains(category.id)) category,
        ],
        filters: [
          for (final category in categories)
            if (_filterIds.contains(category.id)) category,
        ],
        matchEvery: _matchEvery,
        query: _query,
        pause: _pause,
        duplicate: _duplicate,
      ),
    );
  }
}
