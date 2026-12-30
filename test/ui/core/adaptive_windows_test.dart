import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/window.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester tester, Size size) async {
    setWindowSize(tester, size);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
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
  }

  Future<void> fromDrawer(WidgetTester tester, String entry) async {
    await tap(tester, find.byTooltip('Open navigation menu'));
    await tap(tester, find.text(entry));
  }

  final windows = <String, Future<void> Function(WidgetTester tester)>{
    'reminder': (tester) async {
      await fromDrawer(tester, 'Practice');
      await tap(tester, find.byTooltip('Reminder'));
    },
    'check learned': (tester) async {
      await fromDrawer(tester, 'Practice');
      await tap(tester, find.byTooltip('Check learned words'));
    },
    'exercise settings': (tester) async {
      await fromDrawer(tester, 'Practice');
      await tap(tester, find.byTooltip('Exercise settings').first);
    },
    'sign-in': (tester) async {
      await fromDrawer(tester, 'Settings');
      await tap(tester, find.text('Sign in'));
    },
    'language level': (tester) async {
      await tap(tester, find.byTooltip('Change language'));
      await tap(tester, find.text('Manage languages'));
      await tap(tester, find.widgetWithText(ListTile, 'English'));
    },
  };

  for (final MapEntry(key: name, value: open) in windows.entries) {
    testWidgets('$name is a sheet at 500', (tester) async {
      await openApp(tester, const Size(500, 900));
      await open(tester);

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('$name is a dialog at 1000', (tester) async {
      await openApp(tester, const Size(1000, 900));
      await open(tester);

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });
  }

  testWidgets('the language switcher is a sheet at 500', (tester) async {
    await openApp(tester, const Size(500, 900));
    await tap(tester, find.byTooltip('Change language'));

    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('pulling the level wheel keeps its sheet open', (tester) async {
    await openApp(tester, narrowWindow);
    await windows['language level']!(tester);

    await tester.drag(find.byType(ListWheelScrollView), const Offset(0, 200));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
  });
}
