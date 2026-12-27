import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/reminder_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';

import '../../../testing/fakes.dart';

void main() {
  late AppDatabase database;
  late FakePreferences preferences;
  var hidden = <Language>{};

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    preferences = FakePreferences();
    hidden = {};
    addTearDown(database.close);
  });

  ReminderRepository reminders() => ReminderRepository(
    database: database,
    preferences: preferences,
    hiddenLanguages: () async => hidden,
  );

  Future<void> earlier(
    Language language, {
    required Set<int> weekdays,
    required int from,
    int count = 1,
    bool isOn = true,
  }) => database
      .into(database.practiceSchedules)
      .insert(
        PracticeScheduleRow(
          exerciseType: ExerciseType.cards.name,
          studiedLang: language.code,
          weekdays: weekdays.fold(0, (mask, day) => mask | 1 << (day - 1)),
          batchSize: 10,
          reminderEnabled: isOn,
          reminderFromMinutes: from,
          reminderToMinutes: from + 120,
          reminderCount: count,
        ),
      );

  test('is off without an earlier reminder', () async {
    await earlier(Language.en, weekdays: {1}, from: 600, isOn: false);

    expect(await reminders().reminder(), const PracticeReminder());
  });

  test('keeps the days and times of one earlier reminder', () async {
    await earlier(Language.en, weekdays: {2, 4}, from: 600, count: 3);

    expect(
      await reminders().reminder(),
      const PracticeReminder(
        isEnabled: true,
        weekdays: {2, 4},
        count: 3,
        fromMinutes: 600,
        toMinutes: 720,
      ),
    );
  });

  test('takes the earliest times and the days of all', () async {
    await earlier(Language.fr, weekdays: {5}, from: 20 * 60, count: 2);
    await earlier(Language.en, weekdays: {1}, from: 9 * 60);

    expect(
      await reminders().reminder(),
      const PracticeReminder(
        isEnabled: true,
        weekdays: {1, 5},
        fromMinutes: 9 * 60,
        toMinutes: 11 * 60,
      ),
    );
  });

  test('ignores the reminder of a hidden language', () async {
    hidden = {Language.fr};
    await earlier(Language.fr, weekdays: {5}, from: 8 * 60);
    await earlier(Language.en, weekdays: {1}, from: 9 * 60);

    final reminder = await reminders().reminder();

    expect(reminder.weekdays, {1});
    expect(reminder.fromMinutes, 9 * 60);
  });

  test('carries over only once', () async {
    await reminders().reminder();
    await earlier(Language.en, weekdays: {1}, from: 600);

    expect((await reminders().reminder()).isEnabled, isFalse);
  });

  test('keeps the saved reminder', () async {
    const saved = PracticeReminder(
      isEnabled: true,
      weekdays: {6, 7},
      count: 2,
      fromMinutes: 60,
      toMinutes: 120,
    );

    await reminders().save(saved);

    expect(await reminders().reminder(), saved);
  });
}
