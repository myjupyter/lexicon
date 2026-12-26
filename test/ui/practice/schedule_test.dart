import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/notifications/reminder_service.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/ui/practice/view_models/schedule_bloc.dart';
import 'package:lexicon/ui/practice/widgets/schedule_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePracticeRepository repository;

  setUp(() => repository = FakePracticeRepository());

  ScheduleBloc bloc(Language language) => ScheduleBloc(
    practice: fakePractice(repository),
    reminders: fakeReminders(),
    exercise: ExerciseType.cards,
    language: language,
  );

  Future<PracticeSchedule> saved(Language language) =>
      repository.schedule(ExerciseType.cards, language);

  blocTest(
    'saves a portion size for one language only',
    build: () => bloc(Language.fr),
    act: (bloc) async {
      bloc.add(const ScheduleRequested());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const BatchSizeSelected(20))
        ..add(const WeekdayToggled(DateTime.sunday));
    },
    verify: (_) async {
      final french = await saved(Language.fr);
      expect(french.batchSize, 20);
      expect(french.weekdays, {1, 2, 3, 4, 5, 6});
      expect((await saved(Language.en)).batchSize, 10);
    },
  );

  Future<void> open(
    WidgetTester tester,
    Language language, {
    FakeNotificationGateway? gateway,
  }) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<Practice>.value(value: fakePractice(repository)),
          RepositoryProvider<ReminderService>.value(
            value: fakeReminders(gateway: gateway),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                ScheduleScreen.route(context, ExerciseType.cards, language),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the chosen values per language', (tester) async {
    await open(tester, Language.fr);
    expect(find.text('After 30 days'), findsNothing);

    await tester.tap(find.text('20'));
    await tester.tap(find.text('Mon'));
    await tester.tap(find.text('Check learned words'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 60 days'));
    await tester.pumpAndSettle();

    final french = await saved(Language.fr);
    expect(french.batchSize, 20);
    expect(french.weekdays, isNot(contains(DateTime.monday)));
    expect(french.checkLearnedDays, 60);
    expect((await saved(Language.en)).checkLearnedDays, isNull);
  });

  testWidgets('switches the reminder on when allowed', (tester) async {
    final gateway = FakeNotificationGateway();
    await open(tester, Language.en, gateway: gateway);
    expect((await saved(Language.en)).reminderEnabled, isFalse);

    await tester.tap(find.text('Reminder'));
    await tester.pumpAndSettle();

    expect(gateway.permissionRequests, 1);
    expect((await saved(Language.en)).reminderEnabled, isTrue);
    expect(find.text('7:00 PM'), findsOneWidget);

    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AM'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect((await saved(Language.en)).reminderFromMinutes, 7 * 60);
  });

  testWidgets('keeps the reminder off when refused', (tester) async {
    final gateway = FakeNotificationGateway()..isAllowed = false;
    await open(tester, Language.en, gateway: gateway);

    await tester.tap(find.text('Reminder'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Notifications are not allowed'),
      findsOneWidget,
    );
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    expect((await saved(Language.en)).reminderEnabled, isFalse);
  });

  testWidgets('spreads several reminders over an interval', (tester) async {
    await open(tester, Language.en, gateway: FakeNotificationGateway());
    await tester.tap(find.text('Reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Once a day at 7:00 PM'), findsOneWidget);
    expect(find.text('To'), findsNothing);

    await tester.tap(find.text('3×'));
    await tester.pumpAndSettle();

    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(
      find.text('3 times a day: 7:00 PM, 8:00 PM, 9:00 PM'),
      findsOneWidget,
    );
    expect((await saved(Language.en)).reminderCount, 3);
  });

  blocTest(
    'keeps the end of the interval after its start',
    build: () => bloc(Language.en),
    act: (bloc) async {
      bloc.add(const ScheduleRequested());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const ReminderCountSelected(2))
        ..add(const ReminderStartSelected(22 * 60));
    },
    verify: (_) async {
      expect((await saved(Language.en)).reminderTimes, [22 * 60, 23 * 60 + 59]);
    },
  );
}
