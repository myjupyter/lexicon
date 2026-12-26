import 'dart:async';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import 'notification_gateway.dart';

class ReminderService {
  ReminderService({
    required this._gateway,
    required this._schedules,
    required this._hiddenLanguages,
    required this._changes,
  });

  static const _title = 'Time to practise';
  static const _body = 'Your words are waiting.';

  final NotificationGateway _gateway;
  final Future<List<PracticeSchedule>> Function() _schedules;
  final Future<Set<Language>> Function() _hiddenLanguages;
  final List<Stream<void>> _changes;
  final _opened = StreamController<Language>();
  final _subscriptions = <StreamSubscription<Object?>>[];
  Future<void> _pending = Future.value();

  bool get isSupported => _gateway.isSupported;

  Stream<Language> get opened => _opened.stream;

  Future<void> start() async {
    if (!isSupported) return;
    _subscriptions.add(_gateway.taps.listen(_open));
    final launchedBy = await _gateway.initialize();
    if (launchedBy != null) _open(launchedBy);
    for (final changes in _changes) {
      _subscriptions.add(changes.listen((_) => reschedule()));
    }
    await reschedule();
  }

  Future<bool> requestPermission() => _gateway.requestPermission();

  Future<void> reschedule() =>
      _pending = _pending.catchError((_) {}).then((_) => _apply());

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }

  void _open(String payload) => _opened.add(Language.fromCode(payload));

  Future<void> _apply() async {
    final hidden = await _hiddenLanguages();
    final schedules = await _schedules();
    await _gateway.cancelAll();
    for (final schedule in schedules) {
      if (!schedule.reminderEnabled || hidden.contains(schedule.language)) {
        continue;
      }
      for (final weekday in schedule.weekdays) {
        for (final (slot, minutes) in schedule.reminderTimes.indexed) {
          await _gateway.scheduleWeekly(
            id:
                schedule.exercise.index * 1000 +
                schedule.language.index * 100 +
                weekday * 10 +
                slot,
            weekday: weekday,
            minutes: minutes,
            title: _title,
            body: _body,
            payload: schedule.language.code,
          );
        }
      }
    }
  }
}
