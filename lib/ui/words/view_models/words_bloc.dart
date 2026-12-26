import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/word.dart';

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

final class WordsLoaded extends WordsState {
  const WordsLoaded({required this.words});

  final List<SavedWord> words;

  @override
  bool operator ==(Object other) =>
      other is WordsLoaded && listEquals(other.words, words);

  @override
  int get hashCode => Object.hashAll(words);
}

class WordsBloc extends Bloc<WordsRequested, WordsState> {
  WordsBloc({required this._words}) : super(const WordsLoading()) {
    on<WordsRequested>(_onRequested);
  }

  final WordRepository _words;

  Future<void> _onRequested(WordsRequested event, Emitter<WordsState> emit) =>
      emit.forEach(
        _words.watchNewestFirst(),
        onData: (words) => WordsLoaded(words: words),
      );
}
