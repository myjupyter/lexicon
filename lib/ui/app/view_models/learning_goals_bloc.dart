import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

sealed class LearningGoalsEvent {
  const LearningGoalsEvent();
}

final class LearningGoalsRequested extends LearningGoalsEvent {
  const LearningGoalsRequested();
}

@immutable
class LearningGoalsState {
  const LearningGoalsState([this.goals = const {}]);

  final Map<Language, LearningGoal> goals;

  LearningGoal goalOf(Language language) =>
      goals[language] ?? const LearningGoal();

  @override
  bool operator ==(Object other) =>
      other is LearningGoalsState && mapEquals(other.goals, goals);

  @override
  int get hashCode => Object.hashAll(goals.values);
}

class LearningGoalsBloc extends Bloc<LearningGoalsEvent, LearningGoalsState> {
  LearningGoalsBloc(Practice practice) : super(const LearningGoalsState()) {
    on<LearningGoalsRequested>(
      (event, emit) =>
          emit.forEach(practice.watchGoals(), onData: LearningGoalsState.new),
    );
  }
}
