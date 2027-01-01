import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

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

final class WordRefillConfirmed extends WordDetailsEvent {
  const WordRefillConfirmed();
}

final class WordSuggestionAccepted extends WordDetailsEvent {
  const WordSuggestionAccepted();
}

final class WordVariantsChosen extends WordDetailsEvent {
  const WordVariantsChosen(this.variants);

  final List<WordVariant> variants;
}

final class WordVariantAdded extends WordDetailsEvent {
  const WordVariantAdded(this.variant);

  final WordVariant variant;
}

final class WordSenseToggled extends WordDetailsEvent {
  const WordSenseToggled(this.sense);

  final WordSense sense;
}

sealed class WordNotice {
  const WordNotice();
}

final class AlreadySavedNotice extends WordNotice {
  const AlreadySavedNotice(this.lemmas);

  final List<String> lemmas;
}

final class AddedSeparatelyNotice extends WordNotice {
  const AddedSeparatelyNotice(this.lemma);

  final String lemma;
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
  const WordDetailsLoaded(this.saved, {this.notice});

  final SavedWord saved;
  final WordNotice? notice;

  @override
  Object? get _fields => (saved, notice);
}

final class WordDetailsMissing extends WordDetailsState {
  const WordDetailsMissing();
}

final class WordDetailsDeleted extends WordDetailsState {
  const WordDetailsDeleted();
}

final class WordDetailsReplaced extends WordDetailsState {
  const WordDetailsReplaced(this.wordId, {this.alreadySaved = const []});

  final String wordId;
  final List<String> alreadySaved;

  @override
  Object? get _fields => (runtimeType, wordId, alreadySaved.join('\n'));
}

/// The same word under its stable id.
final class WordDetailsRekeyed extends WordDetailsState {
  const WordDetailsRekeyed(this.wordId);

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
    on<WordRefillConfirmed>((event, emit) => _queue.refill(_wordId));
    on<WordSuggestionAccepted>(_onSuggestionAccepted);
    on<WordVariantsChosen>(_onVariantsChosen);
    on<WordVariantAdded>(_onVariantAdded);
    on<WordSenseToggled>(
      (event, emit) => _words.setLearning(_wordId, [
        event.sense.id,
      ], isLearning: !event.sense.isLearning),
    );
  }

  final WordRepository _words;
  final WordQueue _queue;
  final String _wordId;
  bool _isDeleting = false;
  bool _isReplacing = false;
  WordNotice? _notice;

  Future<void> _onRequested(
    WordDetailsRequested event,
    Emitter<WordDetailsState> emit,
  ) => emit.forEach(
    _words.watchWord(_wordId),
    onData: (saved) {
      if (saved != null) return WordDetailsLoaded(saved, notice: _notice);
      if (_isReplacing) return state;
      final currentId = _words.currentId(_wordId);
      if (currentId != _wordId) return WordDetailsRekeyed(currentId);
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
    _isReplacing = true;
    final shownId = await _queue.acceptSuggestion(_wordId);
    if (shownId == _wordId) {
      _isReplacing = false;
    } else {
      emit(WordDetailsReplaced(shownId));
    }
  }

  Future<void> _onVariantsChosen(
    WordVariantsChosen event,
    Emitter<WordDetailsState> emit,
  ) async {
    _isReplacing = true;
    final outcome = await _queue.choose(_wordId, event.variants);
    if (outcome.shownId != _wordId) {
      emit(
        WordDetailsReplaced(
          outcome.shownId,
          alreadySaved: outcome.alreadySaved,
        ),
      );
      return;
    }
    _isReplacing = false;
    if (outcome.alreadySaved.isEmpty) return;
    _announce(AlreadySavedNotice(outcome.alreadySaved), emit);
  }

  Future<void> _onVariantAdded(
    WordVariantAdded event,
    Emitter<WordDetailsState> emit,
  ) async {
    final separate = await _queue.addVariant(_wordId, event.variant);
    if (separate == null) return;
    _announce(
      separate.wasAlreadySaved
          ? AlreadySavedNotice([separate.lemma])
          : AddedSeparatelyNotice(separate.lemma),
      emit,
    );
  }

  void _announce(WordNotice notice, Emitter<WordDetailsState> emit) {
    _notice = notice;
    if (state case WordDetailsLoaded(:final saved)) {
      emit(WordDetailsLoaded(saved, notice: _notice));
    }
  }
}
