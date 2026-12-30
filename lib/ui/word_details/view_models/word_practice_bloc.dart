import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/use_cases/practice/practice.dart';

sealed class WordPracticeEvent {
  const WordPracticeEvent();
}

final class WordPracticeRequested extends WordPracticeEvent {
  const WordPracticeRequested();
}

final class WordForgetConfirmed extends WordPracticeEvent {
  const WordForgetConfirmed();
}

@immutable
class WordPracticeState {
  const WordPracticeState({this.isPractised = false});

  final bool isPractised;

  @override
  bool operator ==(Object other) =>
      other is WordPracticeState && other.isPractised == isPractised;

  @override
  int get hashCode => isPractised.hashCode;
}

class WordPracticeBloc extends Bloc<WordPracticeEvent, WordPracticeState> {
  WordPracticeBloc({required this._practice, required this._wordId})
    : super(const WordPracticeState()) {
    on<WordPracticeRequested>(
      (event, emit) => emit.forEach(
        _practice.watchIsPractised(_wordId),
        onData: (isPractised) => WordPracticeState(isPractised: isPractised),
      ),
    );
    on<WordForgetConfirmed>((event, emit) => _practice.forget(_wordId));
  }

  final Practice _practice;
  final String _wordId;
}
