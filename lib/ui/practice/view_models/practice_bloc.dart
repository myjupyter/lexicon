import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

sealed class PracticeEvent {
  const PracticeEvent();
}

final class PracticeRequested extends PracticeEvent {
  const PracticeRequested();
}

@immutable
class PracticeState {
  const PracticeState({this.exercises});

  final List<ExerciseStatus>? exercises;

  @override
  bool operator ==(Object other) =>
      other is PracticeState && listEquals(other.exercises, exercises);

  @override
  int get hashCode =>
      exercises == null ? 0 : Object.hashAll(exercises as List<Object>);
}

class PracticeBloc extends Bloc<PracticeEvent, PracticeState> {
  PracticeBloc({required this._practice, required this.language})
    : super(const PracticeState()) {
    on<PracticeRequested>(
      (event, emit) => emit.forEach(
        _practice.watchStatuses(language),
        onData: (exercises) => PracticeState(exercises: exercises),
      ),
    );
  }

  final Practice _practice;
  final Language language;
}
