import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/practice/view_models/reminder_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/chip_look.dart';
import '../../../testing/fakes.dart';

void main() {
  late FakeReminderRepository repository;
  late FakeNotificationGateway gateway;

  setUp(() {
    repository = FakeReminderRepository();
    gateway = FakeNotificationGateway();
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(gateway: gateway, repository: repository),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: FakeWordRepository(),
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reminder'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('switches the reminder on when allowed', (tester) async {
    await open(tester);
    expect(find.text('Reminder days'), findsNothing);

    await tap(tester, 'Reminder');

    expect(gateway.permissionRequests, 1);
    expect(repository.value.isEnabled, isTrue);
    expect(gateway.scheduled, hasLength(7));
    expect(find.text('Once a day at 7:00 PM'), findsOneWidget);

    await tap(tester, 'Time');
    await tap(tester, 'AM');
    await tap(tester, 'OK');

    expect(repository.value.fromMinutes, 7 * 60);
  });

  testWidgets('keeps the chosen days', (tester) async {
    await open(tester);
    await tap(tester, 'Reminder');

    await tap(tester, 'Sat');
    await tap(tester, 'Sun');

    expect(repository.value.weekdays, {1, 2, 3, 4, 5});
    expect(gateway.scheduled, hasLength(5));
  });

  testWidgets('draws days with the shared chip look', (tester) async {
    await open(tester);
    await tap(tester, 'Reminder');
    await tap(tester, 'Sat');

    expectSharedChipLook(tester, 'Mon', selected: true);
    expectSharedChipLook(tester, 'Sat', selected: false);
  });

  testWidgets('keeps the reminder off when refused', (tester) async {
    gateway.isAllowed = false;
    await open(tester);

    await tap(tester, 'Reminder');

    expect(
      find.textContaining('Notifications are not allowed'),
      findsOneWidget,
    );
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(repository.value.isEnabled, isFalse);
  });

  testWidgets('spreads several reminders over an interval', (tester) async {
    await open(tester);
    await tap(tester, 'Reminder');
    expect(find.text('To'), findsNothing);

    await tap(tester, '3×');

    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(
      find.text('3 times a day: 7:00 PM, 8:00 PM, 9:00 PM'),
      findsOneWidget,
    );
    expect(repository.value.count, 3);
  });

  blocTest(
    'keeps the end of the interval after its start',
    build: () => ReminderBloc(
      reminders: fakeReminders(gateway: gateway, repository: repository),
    ),
    act: (bloc) async {
      bloc.add(const ReminderRequested());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const ReminderCountSelected(2))
        ..add(const ReminderStartSelected(22 * 60));
    },
    verify: (_) => expect(repository.value.times, [22 * 60, 23 * 60 + 59]),
  );
}
