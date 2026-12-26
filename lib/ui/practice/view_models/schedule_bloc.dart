import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/services/notifications/reminder_service.dart';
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

final class ReminderToggled extends ScheduleEvent {
  const ReminderToggled({required this.isOn});

  final bool isOn;
}

final class ReminderCountSelected extends ScheduleEvent {
  const ReminderCountSelected(this.count);

  final int count;
}

final class ReminderStartSelected extends ScheduleEvent {
  const ReminderStartSelected(this.minutes);

  final int minutes;
}

final class ReminderEndSelected extends ScheduleEvent {
  const ReminderEndSelected(this.minutes);

  final int minutes;
}

@immutable
class ScheduleState {
  const ScheduleState({this.schedule, this.isPermissionRefused = false});

  final PracticeSchedule? schedule;
  final bool isPermissionRefused;

  @override
  bool operator ==(Object other) =>
      other is ScheduleState &&
      other.schedule == schedule &&
      other.isPermissionRefused == isPermissionRefused;

  @override
  int get hashCode => Object.hash(schedule, isPermissionRefused);
}

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  ScheduleBloc({
    required this._practice,
    required this._reminders,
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
    on<ReminderToggled>(_onReminderToggled);
    on<ReminderCountSelected>(
      (event, emit) => _change(
        emit,
        (schedule) =>
            _keepingEndLater(schedule.copyWith(reminderCount: event.count)),
      ),
    );
    on<ReminderStartSelected>(
      (event, emit) => _change(
        emit,
        (schedule) => _keepingEndLater(
          schedule.copyWith(reminderFromMinutes: event.minutes),
        ),
      ),
    );
    on<ReminderEndSelected>(
      (event, emit) => _change(
        emit,
        (schedule) => _keepingStartEarlier(
          schedule.copyWith(reminderToMinutes: event.minutes),
        ),
      ),
    );
  }

  static const _defaultRange = 2 * Duration.minutesPerHour;

  final Practice _practice;
  final ReminderService _reminders;
  final ExerciseType exercise;
  final Language language;

  bool get canRemind => _reminders.isSupported;

  Future<void> _onReminderToggled(
    ReminderToggled event,
    Emitter<ScheduleState> emit,
  ) async {
    if (event.isOn && !await _reminders.requestPermission()) {
      emit(ScheduleState(schedule: state.schedule, isPermissionRefused: true));
      return;
    }
    await _change(
      emit,
      (schedule) => schedule.copyWith(reminderEnabled: event.isOn),
    );
  }

  PracticeSchedule _keepingEndLater(PracticeSchedule schedule) {
    if (schedule.reminderCount == 1 ||
        schedule.reminderToMinutes > schedule.reminderFromMinutes) {
      return schedule;
    }
    return schedule.copyWith(
      reminderToMinutes: min(
        schedule.reminderFromMinutes + _defaultRange,
        Duration.minutesPerDay - 1,
      ),
    );
  }

  PracticeSchedule _keepingStartEarlier(PracticeSchedule schedule) {
    if (schedule.reminderToMinutes > schedule.reminderFromMinutes) {
      return schedule;
    }
    return schedule.copyWith(
      reminderFromMinutes: max(schedule.reminderToMinutes - _defaultRange, 0),
    );
  }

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
