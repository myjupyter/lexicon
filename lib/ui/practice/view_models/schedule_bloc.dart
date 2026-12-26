import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';

sealed class ScheduleEvent {
  const ScheduleEvent();
}

final class ScheduleRequested extends ScheduleEvent {
  const ScheduleRequested();
}

final class WeekdayToggled extends ScheduleEvent {
  const WeekdayToggled(this.weekday);

  final int weekday;
}

final class BatchSizeSelected extends ScheduleEvent {
  const BatchSizeSelected(this.batchSize);

  final int batchSize;
}

final class CheckLearnedSelected extends ScheduleEvent {
  const CheckLearnedSelected(this.days);

  final int? days;
}

@immutable
class ScheduleState {
  const ScheduleState({this.schedule});

  final PracticeSchedule? schedule;

  @override
  bool operator ==(Object other) =>
      other is ScheduleState && other.schedule == schedule;

  @override
  int get hashCode => schedule.hashCode;
}

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  ScheduleBloc({
    required this._practice,
    required this.exercise,
    required this.language,
  }) : super(const ScheduleState()) {
    on<ScheduleRequested>(
      (event, emit) async => emit(
        ScheduleState(schedule: await _practice.schedule(exercise, language)),
      ),
    );
    on<WeekdayToggled>(
      (event, emit) => _change(
        emit,
        (schedule) => schedule.copyWith(
          weekdays: schedule.weekdays.contains(event.weekday)
              ? schedule.weekdays.difference({event.weekday})
              : schedule.weekdays.union({event.weekday}),
        ),
      ),
    );
    on<BatchSizeSelected>(
      (event, emit) => _change(
        emit,
        (schedule) => schedule.copyWith(batchSize: event.batchSize),
      ),
    );
    on<CheckLearnedSelected>(
      (event, emit) => _change(
        emit,
        (schedule) => schedule.copyWith(checkLearnedDays: () => event.days),
      ),
    );
  }

  final Practice _practice;
  final ExerciseType exercise;
  final Language language;

  Future<void> _change(
    Emitter<ScheduleState> emit,
    PracticeSchedule Function(PracticeSchedule schedule) change,
  ) async {
    final current = state.schedule;
    if (current == null) return;
    final next = change(current);
    emit(ScheduleState(schedule: next));
    await _practice.saveSchedule(next);
  }
}
