import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes.dart';

void main() {
  late FakeNotificationGateway gateway;
  late FakeReminderRepository repository;
  late LanguageRepository languages;
  late Reminders reminders;

  void arrange([PracticeReminder saved = const PracticeReminder()]) {
    gateway = FakeNotificationGateway();
    repository = FakeReminderRepository(saved);
    languages = fakeLanguages([Language.en, Language.fr]);
    reminders = fakeReminders(gateway: gateway, repository: repository);
  }

  const mondayAndFriday = PracticeReminder(
    isEnabled: true,
    weekdays: {DateTime.monday, DateTime.friday},
  );

  List<int> weekdays() =>
      [for (final reminder in gateway.scheduled.values) reminder.weekday]
        ..sort();

  test('schedules the saved reminder at startup on the chosen days', () async {
    arrange(mondayAndFriday);

    await reminders.start();

    expect(weekdays(), [DateTime.monday, DateTime.friday]);
    expect(gateway.scheduled.values.first.minutes, 19 * 60);
  });

  test('reschedules when the reminder is switched off', () async {
    arrange();
    await reminders.start();
    await reminders.save(mondayAndFriday);
    expect(gateway.scheduled, hasLength(2));

    await reminders.save(mondayAndFriday.copyWith(isEnabled: false));

    expect(gateway.scheduled, isEmpty);
  });

  test('schedules every time of each day', () async {
    arrange();
    await reminders.start();

    await reminders.save(
      mondayAndFriday.copyWith(
        fromMinutes: 10 * 60,
        toMinutes: 20 * 60,
        count: 3,
      ),
    );

    expect(gateway.scheduled, hasLength(6));
    expect(
      {for (final reminder in gateway.scheduled.values) reminder.minutes},
      {10 * 60, 15 * 60, 20 * 60},
    );
  });

  test('schedules nothing without days', () async {
    arrange(mondayAndFriday.copyWith(weekdays: const {}));

    await reminders.start();

    expect(gateway.scheduled, isEmpty);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: reminders,
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: languages,
        wordRepository: FakeWordRepository(),
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder practiceTitle() =>
      find.descendant(of: find.byType(AppBar), matching: find.text('Practice'));

  testWidgets('opens practice of the active language on a tap', (tester) async {
    arrange();
    await reminders.start();
    await languages.activate(Language.fr);
    await pumpApp(tester);

    gateway.tap('practice');
    await tester.pumpAndSettle();

    expect(practiceTitle(), findsOneWidget);
    expect((await languages.selection()).active, Language.fr);
  });

  testWidgets('opens practice when a reminder launched the app', (
    tester,
  ) async {
    arrange();
    gateway.launchedBy = 'practice';
    await reminders.start();

    await pumpApp(tester);

    expect(practiceTitle(), findsOneWidget);
  });
}
