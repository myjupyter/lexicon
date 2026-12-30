import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/domain/models/source_context.dart';

sealed class WordTextsEvent {
  const WordTextsEvent();
}

final class WordTextsRequested extends WordTextsEvent {
  const WordTextsRequested();
}

@immutable
class WordTextsState {
  const WordTextsState([this.texts = const []]);

  final List<WordContext> texts;

  Set<(int, int)> get metSenses => {
    for (final WordContext(:link) in texts)
      if ((link.groupIndex, link.senseIndex) case (final group?, final sense?))
        (group, sense),
  };

  @override
  bool operator ==(Object other) =>
      other is WordTextsState && listEquals(other.texts, texts);

  @override
  int get hashCode => Object.hashAll(texts);
}

class WordTextsBloc extends Bloc<WordTextsEvent, WordTextsState> {
  WordTextsBloc({required this._contexts, required this._wordId})
    : super(const WordTextsState()) {
    on<WordTextsRequested>(
      (event, emit) => emit.forEach(
        _contexts.watchByWord(_wordId),
        onData: WordTextsState.new,
      ),
    );
  }

  final ContextRepository _contexts;
  final String _wordId;
}
