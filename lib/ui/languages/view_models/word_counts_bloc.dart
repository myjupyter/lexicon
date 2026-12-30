import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';

class WordCountsRequested {
  const WordCountsRequested(this.languages);

  final List<Language> languages;
}

class WordCountsBloc extends Bloc<WordCountsRequested, Map<Language, int>> {
  WordCountsBloc(this._words) : super(const {}) {
    on<WordCountsRequested>(_onRequested);
  }

  final WordRepository _words;

  Future<void> _onRequested(
    WordCountsRequested event,
    Emitter<Map<Language, int>> emit,
  ) => Future.wait([
    for (final language in event.languages)
      emit.onEach(
        _words.watchCount(language),
        onData: (count) => emit({...state, language: count}),
      ),
  ]);
}
