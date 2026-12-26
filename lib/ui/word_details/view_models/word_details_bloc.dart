import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/word_queue.dart';

sealed class WordDetailsEvent {
  const WordDetailsEvent();
}

final class WordDetailsRequested extends WordDetailsEvent {
  const WordDetailsRequested();
}

final class WordDeletionConfirmed extends WordDetailsEvent {
  const WordDeletionConfirmed();
}

final class WordRetryRequested extends WordDetailsEvent {
  const WordRetryRequested();
}

final class WordSuggestionAccepted extends WordDetailsEvent {
  const WordSuggestionAccepted();
}

@immutable
sealed class WordDetailsState {
  const WordDetailsState();

  Object? get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other is WordDetailsState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class WordDetailsLoading extends WordDetailsState {
  const WordDetailsLoading();
}

final class WordDetailsLoaded extends WordDetailsState {
  const WordDetailsLoaded(this.saved);

  final SavedWord saved;

  @override
  Object? get _fields => saved;
}

final class WordDetailsMissing extends WordDetailsState {
  const WordDetailsMissing();
}

final class WordDetailsDeleted extends WordDetailsState {
  const WordDetailsDeleted();
}

final class WordDetailsReplaced extends WordDetailsState {
  const WordDetailsReplaced(this.wordId);

  final String wordId;

  @override
  Object? get _fields => (runtimeType, wordId);
}

class WordDetailsBloc extends Bloc<WordDetailsEvent, WordDetailsState> {
  WordDetailsBloc({
    required this._words,
    required this._queue,
    required this._wordId,
  }) : super(const WordDetailsLoading()) {
    on<WordDetailsRequested>(_onRequested);
    on<WordDeletionConfirmed>(_onDeletionConfirmed);
    on<WordRetryRequested>((event, emit) => _queue.retry(_wordId));
    on<WordSuggestionAccepted>(_onSuggestionAccepted);
  }

  final WordRepository _words;
  final WordQueue _queue;
  final String _wordId;
  bool _isDeleting = false;
  bool _isAcceptingSuggestion = false;

  Future<void> _onRequested(
    WordDetailsRequested event,
    Emitter<WordDetailsState> emit,
  ) => emit.forEach(
    _words.watchWord(_wordId),
    onData: (saved) {
      if (saved != null) return WordDetailsLoaded(saved);
      if (_isAcceptingSuggestion) return state;
      return _isDeleting
          ? const WordDetailsDeleted()
          : const WordDetailsMissing();
    },
  );

  Future<void> _onDeletionConfirmed(
    WordDeletionConfirmed event,
    Emitter<WordDetailsState> emit,
  ) async {
    _isDeleting = true;
    await _queue.delete(_wordId);
    emit(const WordDetailsDeleted());
  }

  Future<void> _onSuggestionAccepted(
    WordSuggestionAccepted event,
    Emitter<WordDetailsState> emit,
  ) async {
    _isAcceptingSuggestion = true;
    final shownId = await _queue.acceptSuggestion(_wordId);
    if (shownId == _wordId) {
      _isAcceptingSuggestion = false;
    } else {
      emit(WordDetailsReplaced(shownId));
    }
  }
}
