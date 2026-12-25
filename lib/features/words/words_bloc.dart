import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/word_entry.dart';
import '../../services/settings_service.dart';
import '../../services/word_service.dart';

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

  final WordService _words;
  final SettingsService _settings;

  Future<void> _onRequested(
    WordsRequested event,
    Emitter<WordsState> emit,
  ) async {
    emit(
      WordsLoaded(
        words: await _words.listWords(),
        hasApiKey: await _settings.hasApiKey(),
      ),
    );
  }
}
