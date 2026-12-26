import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/word_queue.dart';

final class WordsRequested {
  const WordsRequested();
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
  const WordsLoaded({required this.words, this.pause, this.duplicate});

  final List<SavedWord> words;
  final StepError? pause;
  final DuplicateNotice? duplicate;

  @override
  bool operator ==(Object other) =>
      other is WordsLoaded &&
      listEquals(other.words, words) &&
      other.pause == pause &&
      other.duplicate == duplicate;

  @override
  int get hashCode => Object.hash(Object.hashAll(words), pause, duplicate);
}

class WordsBloc extends Bloc<WordsRequested, WordsState> {
  WordsBloc({required this._words, required this._queue})
    : super(const WordsLoading()) {
    on<WordsRequested>(_onRequested);
  }

  final WordRepository _words;
  final WordQueue _queue;

  Future<void> _onRequested(
    WordsRequested event,
    Emitter<WordsState> emit,
  ) async {
    List<SavedWord>? words;
    var pause = _queue.pause;
    DuplicateNotice? duplicate;
    void emitLoaded() {
      if (words case final words?) {
        emit(WordsLoaded(words: words, pause: pause, duplicate: duplicate));
      }
    }

    await Future.wait([
      emit.onEach(
        _words.watchNewestFirst(),
        onData: (latest) {
          words = latest;
          emitLoaded();
        },
      ),
      emit.onEach(
        _queue.pauseChanges,
        onData: (latest) {
          pause = latest;
          emitLoaded();
        },
      ),
      emit.onEach(
        _queue.duplicates,
        onData: (lemma) {
          duplicate = DuplicateNotice(lemma);
          emitLoaded();
        },
      ),
    ]);
  }
}
