import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/word_entry.dart';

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
  const WordsLoaded({required this.words, required this.hasApiKey});

  final List<WordEntry> words;
  final bool hasApiKey;

  @override
  bool operator ==(Object other) =>
      other is WordsLoaded &&
      listEquals(other.words, words) &&
      other.hasApiKey == hasApiKey;

  @override
  int get hashCode => Object.hash(Object.hashAll(words), hasApiKey);
}

class WordsBloc extends Bloc<WordsRequested, WordsState> {
  WordsBloc({required this._words, required this._settings})
    : super(const WordsLoading()) {
    on<WordsRequested>(_onRequested);
  }

  final WordRepository _words;
  final SettingsRepository _settings;

  Future<void> _onRequested(
    WordsRequested event,
    Emitter<WordsState> emit,
  ) async {
    emit(
      WordsLoaded(
        words: await _words.listNewestFirst(),
        hasApiKey: await _settings.hasApiKey(),
      ),
    );
  }
}
