import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';

sealed class ReminderEvent {
  const ReminderEvent();
}

final class ReminderRequested extends ReminderEvent {
  const ReminderRequested();
}

final class ReminderToggled extends ReminderEvent {
  const ReminderToggled({required this.isOn});

  final bool isOn;
}

final class ReminderWeekdayToggled extends ReminderEvent {
  const ReminderWeekdayToggled(this.weekday);

  final int weekday;
}

final class ReminderCountSelected extends ReminderEvent {
  const ReminderCountSelected(this.count);

  final int count;
}

final class ReminderStartSelected extends ReminderEvent {
  const ReminderStartSelected(this.minutes);

  final int minutes;
}

final class ReminderEndSelected extends ReminderEvent {
  const ReminderEndSelected(this.minutes);

  final int minutes;
}

@immutable
class ReminderState {
  const ReminderState({this.reminder, this.isPermissionRefused = false});

  final PracticeReminder? reminder;
  final bool isPermissionRefused;

  @override
  bool operator ==(Object other) =>
      other is ReminderState &&
      other.reminder == reminder &&
      other.isPermissionRefused == isPermissionRefused;

  @override
  int get hashCode => Object.hash(reminder, isPermissionRefused);
}

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  ReminderBloc({required this._reminders}) : super(const ReminderState()) {
    on<ReminderRequested>(
      (event, emit) async =>
          emit(ReminderState(reminder: await _reminders.current())),
    );
    on<ReminderToggled>(_onToggled);
    on<ReminderWeekdayToggled>(
      (event, emit) => _change(
        emit,
        (reminder) => reminder.copyWith(
          weekdays: reminder.weekdays.contains(event.weekday)
              ? reminder.weekdays.difference({event.weekday})
              : reminder.weekdays.union({event.weekday}),
        ),
      ),
    );
    on<ReminderCountSelected>(
      (event, emit) => _change(
        emit,
        (reminder) => _keepingEndLater(reminder.copyWith(count: event.count)),
      ),
    );
    on<ReminderStartSelected>(
      (event, emit) => _change(
        emit,
        (reminder) =>
            _keepingEndLater(reminder.copyWith(fromMinutes: event.minutes)),
      ),
    );
    on<ReminderEndSelected>(
      (event, emit) => _change(
        emit,
        (reminder) =>
            _keepingStartEarlier(reminder.copyWith(toMinutes: event.minutes)),
      ),
    );
  }

  static const _defaultRange = 2 * Duration.minutesPerHour;

  final Reminders _reminders;

  Future<void> _onToggled(
    ReminderToggled event,
    Emitter<ReminderState> emit,
  ) async {
    if (event.isOn && !await _reminders.requestPermission()) {
      emit(ReminderState(reminder: state.reminder, isPermissionRefused: true));
      return;
    }
    await _change(emit, (reminder) => reminder.copyWith(isEnabled: event.isOn));
  }

  PracticeReminder _keepingEndLater(PracticeReminder reminder) {
    if (reminder.count == 1 || reminder.toMinutes > reminder.fromMinutes) {
      return reminder;
    }
    return reminder.copyWith(
      toMinutes: min(
        reminder.fromMinutes + _defaultRange,
        Duration.minutesPerDay - 1,
      ),
    );
  }

  PracticeReminder _keepingStartEarlier(PracticeReminder reminder) {
    if (reminder.toMinutes > reminder.fromMinutes) return reminder;
    return reminder.copyWith(
      fromMinutes: max(reminder.toMinutes - _defaultRange, 0),
    );
  }

  Future<void> _change(
    Emitter<ReminderState> emit,
    PracticeReminder Function(PracticeReminder reminder) change,
  ) async {
    final current = state.reminder;
    if (current == null) return;
    final next = change(current);
    emit(ReminderState(reminder: next));
    await _reminders.save(next);
  }
}
