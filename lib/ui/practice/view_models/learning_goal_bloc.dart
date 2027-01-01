import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

sealed class LearningGoalEvent {
  const LearningGoalEvent();
}

final class LearningGoalRequested extends LearningGoalEvent {
  const LearningGoalRequested();
}

final class ExerciseToggled extends LearningGoalEvent {
  const ExerciseToggled(this.exercise);

  final ExerciseType exercise;
}

final class ExtraRepetitionsSelected extends LearningGoalEvent {
  const ExtraRepetitionsSelected(this.count);

  final int count;
}

final class GoalChangeAnswered extends LearningGoalEvent {
  const GoalChangeAnswered({required this.isConfirmed});

  final bool isConfirmed;
}

typedef GoalChange = ({LearningGoal goal, int returning});

@immutable
class LearningGoalState {
  const LearningGoalState({this.goal, this.pending});

  final LearningGoal? goal;
  final GoalChange? pending;

  @override
  bool operator ==(Object other) =>
      other is LearningGoalState &&
      other.goal == goal &&
      other.pending == pending;

  @override
  int get hashCode => Object.hash(goal, pending);
}

class LearningGoalBloc extends Bloc<LearningGoalEvent, LearningGoalState> {
  LearningGoalBloc({required this._practice, required this.language})
    : super(const LearningGoalState()) {
    on<LearningGoalEvent>(
      (event, emit) => switch (event) {
        LearningGoalRequested() => _onRequested(emit),
        ExerciseToggled() => _onExerciseToggled(event, emit),
        ExtraRepetitionsSelected() => _onRepetitionsSelected(event, emit),
        GoalChangeAnswered() => _onChangeAnswered(event, emit),
      },
      // One at a time, so that a change starts from the saved goal.
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  final Practice _practice;
  final Language language;

  Future<void> _onRequested(Emitter<LearningGoalState> emit) async =>
      emit(LearningGoalState(goal: await _practice.goal(language)));

  Future<void> _onRepetitionsSelected(
    ExtraRepetitionsSelected event,
    Emitter<LearningGoalState> emit,
  ) async {
    final goal = state.goal;
    if (goal == null) return;
    await _save(goal.copyWith(extraRepetitions: event.count), emit);
  }

  Future<void> _onChangeAnswered(
    GoalChangeAnswered event,
    Emitter<LearningGoalState> emit,
  ) async {
    final pending = state.pending;
    if (pending == null) return;
    if (event.isConfirmed) {
      await _save(pending.goal, emit);
    } else {
      emit(LearningGoalState(goal: state.goal));
    }
  }

  Future<void> _onExerciseToggled(
    ExerciseToggled event,
    Emitter<LearningGoalState> emit,
  ) async {
    final goal = state.goal;
    if (goal == null) return;
    final exercises = goal.exercises.contains(event.exercise)
        ? goal.exercises.difference({event.exercise})
        : goal.exercises.union({event.exercise});
    if (exercises.isEmpty) return;
    final next = goal.copyWith(exercises: exercises);
    final returning = await _practice.returningSenses(language, next);
    if (returning == 0) return _save(next, emit);
    emit(
      LearningGoalState(
        goal: goal,
        pending: (goal: next, returning: returning),
      ),
    );
  }

  Future<void> _save(LearningGoal goal, Emitter<LearningGoalState> emit) async {
    emit(LearningGoalState(goal: goal));
    await _practice.saveGoal(language, goal);
  }
}
