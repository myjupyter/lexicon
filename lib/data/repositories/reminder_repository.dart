import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

class ReminderRepository {
  ReminderRepository({
    required this._database,
    required this._preferences,
    required this._hiddenLanguages,
  });

  static const _entry = 'practice_reminder';

  final AppDatabase _database;
  final SharedPreferencesAsync _preferences;
  final Future<Set<Language>> Function() _hiddenLanguages;

  Future<PracticeReminder> reminder() async {
    final saved = await _preferences.getString(_entry);
    if (saved != null) return _decode(saved);
    final carried = await _carriedOver();
    await save(carried);
    return carried;
  }

  Future<void> save(PracticeReminder reminder) => _preferences.setString(
    _entry,
    jsonEncode({
      'enabled': reminder.isEnabled,
      'weekdays': reminder.weekdays.toList()..sort(),
      'count': reminder.count,
      'from': reminder.fromMinutes,
      'to': reminder.toMinutes,
    }),
  );

  PracticeReminder _decode(String saved) {
    final json = jsonDecode(saved) as Map<String, dynamic>;
    return PracticeReminder(
      isEnabled: json['enabled'] as bool,
      weekdays: (json['weekdays'] as List).cast<int>().toSet(),
      count: json['count'] as int,
      fromMinutes: json['from'] as int,
      toMinutes: json['to'] as int,
    );
  }

  Future<PracticeReminder> _carriedOver() async {
    final hidden = await _hiddenLanguages();
    final rows = await _database.select(_database.practiceSchedules).get();
    final reminding = [
      for (final row in rows)
        if (row.reminderEnabled &&
            !hidden.contains(Language.fromCode(row.studiedLang)))
          row,
    ]..sort((a, b) => a.reminderFromMinutes.compareTo(b.reminderFromMinutes));
    if (reminding.isEmpty) return const PracticeReminder();
    final earliest = reminding.first;
    return PracticeReminder(
      isEnabled: true,
      weekdays: {
        for (var day = 1; day <= 7; day++)
          if (reminding.any((row) => row.weekdays & 1 << (day - 1) != 0)) day,
      },
      count: earliest.reminderCount,
      fromMinutes: earliest.reminderFromMinutes,
      toMinutes: earliest.reminderToMinutes,
    );
  }
}
