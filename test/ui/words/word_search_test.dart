import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakeWordQueue queue;

  Future<void> openApp(WidgetTester tester) async {
    final words = FakeWordRepository([englishReceive(), russianRun()]);
    queue = FakeWordQueue(words);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages([Language.en, Language.fr]),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
  }

  final run = find.textContaining('run  /');
  final receive = find.textContaining('receive  /');
  final field = find.widgetWithText(TextField, 'Search words');

  Future<void> openSearch(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await openSearch(tester);
    await tester.enterText(field, query);
    await tester.pumpAndSettle();
  }

  Future<void> leaveField(WidgetTester tester) async {
    await tester.tapAt(tester.getCenter(find.byType(Scaffold)));
    await tester.pumpAndSettle();
  }

  bool hasKeyboard(WidgetTester tester) => tester.testTextInput.isVisible;

  testWidgets('opens the field with the keyboard', (tester) async {
    await openApp(tester);
    expect(field, findsNothing);

    await openSearch(tester);

    expect(field, findsOneWidget);
    expect(hasKeyboard(tester), isTrue);
  });

  testWidgets('lists only the matching words', (tester) async {
    await openApp(tester);

    await search(tester, 'бег');

    expect(run, findsOneWidget);
    expect(receive, findsNothing);
  });

  testWidgets('tells that nothing matches', (tester) async {
    await openApp(tester);

    await search(tester, 'zzz');

    expect(find.text('No matching words'), findsOneWidget);
  });

  testWidgets('hides an empty field that loses focus', (tester) async {
    await openApp(tester);
    await openSearch(tester);

    await leaveField(tester);

    expect(field, findsNothing);
  });

  testWidgets('keeps a field with text and focuses it again', (tester) async {
    await openApp(tester);
    await search(tester, 'бег');

    await leaveField(tester);
    expect(field, findsOneWidget);
    expect(hasKeyboard(tester), isFalse);
    expect(receive, findsNothing);

    await openSearch(tester);
    expect(hasKeyboard(tester), isTrue);
  });

  testWidgets('clearing hides the field and shows all words', (tester) async {
    await openApp(tester);
    await search(tester, 'бег');

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(field, findsNothing);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('adding a word clears the search', (tester) async {
    await openApp(tester);
    await search(tester, 'бег');
    queue.onAdd = (_) async => const AddedWord('new-id');

    await tester.tap(find.byType(AddButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'ship');
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();

    expect(field, findsNothing);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('switching the language closes the search', (tester) async {
    await openApp(tester);
    await search(tester, 'бег');

    Future<void> tapInDrawer(String item) async {
      await tester.tap(
        find.descendant(of: find.byType(Drawer), matching: find.text(item)),
      );
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tapInDrawer('Languages');
    await tapInDrawer('Français');

    expect(field, findsNothing);
    expect(find.text('No matching words'), findsNothing);
  });
}
