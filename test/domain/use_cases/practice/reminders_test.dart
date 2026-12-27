import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes.dart';

void main() {
  late FakeNotificationGateway gateway;
  late FakePracticeRepository practice;
  late LanguageRepository languages;
  late Reminders reminders;

  void arrange() {
    gateway = FakeNotificationGateway();
    practice = FakePracticeRepository();
    languages = fakeLanguages([Language.en, Language.fr]);
    reminders = fakeReminders(
      gateway: gateway,
      practice: practice,
      languages: languages,
    );
  }

  Future<void> save(Language language, {bool isOn = true}) async {
    await practice.saveSchedule(
      PracticeSchedule(
        exercise: ExerciseType.cards,
        language: language,
        weekdays: const {DateTime.monday, DateTime.friday},
        reminderEnabled: isOn,
      ),
    );
    await pumpEventQueue();
  }

  List<int> weekdaysOf(String payload) => [
    for (final reminder in gateway.scheduled.values)
      if (reminder.payload == payload) reminder.weekday,
  ]..sort();

  test('schedules saved reminders at startup on the chosen days', () async {
    arrange();
    await save(Language.en);

    await reminders.start();

    expect(weekdaysOf('en'), [DateTime.monday, DateTime.friday]);
    expect(gateway.scheduled.values.first.minutes, 19 * 60);
  });

  test('reschedules when a reminder is switched off', () async {
    arrange();
    await reminders.start();
    await save(Language.en);
    expect(gateway.scheduled, hasLength(2));

    await save(Language.en, isOn: false);

    expect(gateway.scheduled, isEmpty);
  });

  test('drops a hidden language and restores it', () async {
    arrange();
    await reminders.start();
    await save(Language.en);
    await save(Language.fr);

    await languages.choose({Language.en});
    await pumpEventQueue();
    expect(weekdaysOf('fr'), isEmpty);
    expect(weekdaysOf('en'), hasLength(2));

    await languages.choose({Language.en, Language.fr});
    await pumpEventQueue();
    expect(weekdaysOf('fr'), hasLength(2));
  });

  test('schedules every time of each day', () async {
    arrange();
    await reminders.start();

    await practice.saveSchedule(
      const PracticeSchedule(
        exercise: ExerciseType.cards,
        language: Language.en,
        weekdays: {DateTime.monday, DateTime.friday},
        reminderEnabled: true,
        reminderFromMinutes: 10 * 60,
        reminderToMinutes: 20 * 60,
        reminderCount: 3,
      ),
    );
    await pumpEventQueue();

    expect(gateway.scheduled, hasLength(6));
    expect(
      {for (final reminder in gateway.scheduled.values) reminder.minutes},
      {10 * 60, 15 * 60, 20 * 60},
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      LexiconApp(
        reviews: fakeReviews(),
        reminders: reminders,
        gapPreparation: fakePreparation(),
        practice: fakePractice(practice),
        textTranslator: FakeTextTranslator(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: languages,
        wordRepository: practice.words,
        categoryRepository: FakeCategoryRepository(),
        wordQueue: FakeWordQueue(practice.words),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder practiceTitle() =>
      find.descendant(of: find.byType(AppBar), matching: find.text('Practice'));

  testWidgets('opens practice of the tapped language', (tester) async {
    arrange();
    await reminders.start();
    await pumpApp(tester);

    gateway.tap('fr');
    await tester.pumpAndSettle();

    expect(practiceTitle(), findsOneWidget);
    expect((await languages.selection()).active, Language.fr);
  });

  testWidgets('opens practice when a reminder launched the app', (
    tester,
  ) async {
    arrange();
    gateway.launchedBy = 'en';
    await reminders.start();

    await pumpApp(tester);

    expect(practiceTitle(), findsOneWidget);
  });
}
