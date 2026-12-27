import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';

sealed class ExerciseSettingsEvent {
  const ExerciseSettingsEvent();
}

final class ExerciseSettingsRequested extends ExerciseSettingsEvent {
  const ExerciseSettingsRequested();
}

final class BatchSizeSelected extends ExerciseSettingsEvent {
  const BatchSizeSelected(this.batchSize);

  final int batchSize;
}

final class CheckLearnedSelected extends ExerciseSettingsEvent {
  const CheckLearnedSelected(this.days);

  final int? days;
}

@immutable
class ExerciseSettingsState {
  const ExerciseSettingsState({this.settings});

  final PracticeSettings? settings;

  @override
  bool operator ==(Object other) =>
      other is ExerciseSettingsState && other.settings == settings;

  @override
  int get hashCode => settings.hashCode;
}

class ExerciseSettingsBloc
    extends Bloc<ExerciseSettingsEvent, ExerciseSettingsState> {
  ExerciseSettingsBloc({
    required this._practice,
    required this.exercise,
    required this.language,
  }) : super(const ExerciseSettingsState()) {
    on<ExerciseSettingsRequested>(
      (event, emit) async => emit(
        ExerciseSettingsState(
          settings: await _practice.settings(exercise, language),
        ),
      ),
    );
    on<BatchSizeSelected>(
      (event, emit) => _change(
        emit,
        (settings) => settings.copyWith(batchSize: event.batchSize),
      ),
    );
    on<CheckLearnedSelected>(
      (event, emit) => _change(
        emit,
        (settings) => settings.copyWith(checkLearnedDays: () => event.days),
      ),
    );
  }

  final Practice _practice;
  final ExerciseType exercise;
  final Language language;

  Future<void> _change(
    Emitter<ExerciseSettingsState> emit,
    PracticeSettings Function(PracticeSettings settings) change,
  ) async {
    final current = state.settings;
    if (current == null) return;
    final next = change(current);
    emit(ExerciseSettingsState(settings: next));
    await _practice.saveSettings(next);
  }
}
