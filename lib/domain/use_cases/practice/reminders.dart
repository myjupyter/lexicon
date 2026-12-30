import 'dart:async';

import 'package:lexicon/data/repositories/reminder_repository.dart';
import 'package:lexicon/domain/models/notification_gateway.dart';
import 'package:lexicon/domain/models/practice.dart';

class Reminders {
  Reminders({required this._gateway, required this._repository});

  static const _title = 'Time to practise';
  static const _body = 'Your words are waiting.';
  static const _payload = 'practice';

  final NotificationGateway _gateway;
  final ReminderRepository _repository;
  final _opened = StreamController<void>();
  StreamSubscription<String>? _taps;
  Future<void> _pending = Future.value();

  bool get isSupported => _gateway.isSupported;

  Stream<void> get opened => _opened.stream;

  Future<void> start() async {
    if (!isSupported) return;
    _taps = _gateway.taps.listen((_) => _opened.add(null));
    final launchedBy = await _gateway.initialize();
    if (launchedBy != null) _opened.add(null);
    await reschedule();
  }

  Future<bool> requestPermission() => _gateway.requestPermission();

  Future<PracticeReminder> current() => _repository.reminder();

  Future<void> save(PracticeReminder reminder) async {
    await _repository.save(reminder);
    await reschedule();
  }

  Future<void> reschedule() =>
      _pending = _pending.catchError((_) {}).then((_) => _apply());

  Future<void> dispose() async => _taps?.cancel();

  Future<void> _apply() async {
    if (!isSupported) return;
    final reminder = await _repository.reminder();
    await _gateway.cancelAll();
    if (!reminder.isEnabled) return;
    for (final weekday in reminder.weekdays) {
      for (final (slot, minutes) in reminder.times.indexed) {
        await _gateway.scheduleWeekly(
          id: weekday * 10 + slot,
          weekday: weekday,
          minutes: minutes,
          title: _title,
          body: _body,
          payload: _payload,
        );
      }
    }
  }
}
