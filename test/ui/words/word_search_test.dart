import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:lexicon/ui/words/widgets/word_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';
import '../../../testing/window.dart';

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
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages([Language.en, Language.fr]),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openNarrow(WidgetTester tester) async {
    setWindowSize(tester, narrowWindow);
    await openApp(tester);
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

  final title = find.text('English');
  final back = find.byTooltip('Back');
  final clear = find.byTooltip('Clear search');

  Future<void> leaveField(WidgetTester tester) async {
    await tester.tapAt(tester.getCenter(find.byType(Scaffold)));
    await tester.pumpAndSettle();
  }

  bool hasKeyboard(WidgetTester tester) => tester.testTextInput.isVisible;

  testWidgets('replaces the app bar with a focused field', (tester) async {
    await openNarrow(tester);
    expect(field, findsNothing);

    await openSearch(tester);

    expect(field, findsOneWidget);
    expect(title, findsNothing);
    expect(back, findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    expect(clear, findsNothing);
    expect(hasKeyboard(tester), isTrue);
  });

  testWidgets('lists only the matching words', (tester) async {
    await openNarrow(tester);

    await search(tester, 'бег');

    expect(run, findsOneWidget);
    expect(receive, findsNothing);
  });

  testWidgets('tells that nothing matches', (tester) async {
    await openNarrow(tester);

    await search(tester, 'zzz');

    expect(find.text('No words found'), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Try another word or category.'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  List<String> marked(WidgetTester tester, Color color) {
    final marks = <String>[];
    for (final text in tester.widgetList<RichText>(
      find.descendant(
        of: find.byType(WordTile),
        matching: find.byType(RichText),
      ),
    )) {
      text.text.visitChildren((span) {
        if (span is TextSpan && span.style?.backgroundColor == color) {
          marks.add(span.text!);
        }
        return true;
      });
    }
    return marks;
  }

  for (final (brightness, color) in [
    (Brightness.light, const Color(0xFFFFE58A)),
    (Brightness.dark, const Color(0xFF6B5A00)),
  ]) {
    testWidgets('marks the headword and preview in ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await openNarrow(tester);

      await search(tester, 'RU');
      expect(marked(tester, color), ['ru']);

      await tester.enterText(field, 'бег');
      await tester.pumpAndSettle();
      expect(marked(tester, color), ['бег']);
    });
  }

  testWidgets('lists a match that the card does not show without a mark', (
    tester,
  ) async {
    await openNarrow(tester);

    await search(tester, 'ran');

    expect(run, findsOneWidget);
    expect(marked(tester, const Color(0xFFFFE58A)), isEmpty);
  });

  for (final (way, goBack) in <(String, Future<void> Function(WidgetTester))>[
    ('the back button', (tester) => tester.tap(back)),
    ('system back', (tester) async => tester.binding.handlePopRoute()),
  ]) {
    testWidgets('$way clears the search and stays on the screen', (
      tester,
    ) async {
      await openNarrow(tester);
      await search(tester, 'бег');

      await goBack(tester);
      await tester.pumpAndSettle();

      expect(field, findsNothing);
      expect(title, findsOneWidget);
      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);
    });
  }

  testWidgets('clearing keeps the field and shows all words', (tester) async {
    await openNarrow(tester);
    await search(tester, 'бег');

    await tester.tap(clear);
    await tester.pumpAndSettle();

    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(receive, findsOneWidget);
  });

  testWidgets('a tap outside closes an empty field', (tester) async {
    await openNarrow(tester);
    await search(tester, '');

    await leaveField(tester);

    expect(field, findsNothing);
    expect(title, findsOneWidget);
    expect(hasKeyboard(tester), isFalse);
  });

  testWidgets('a tap outside keeps a field with text', (tester) async {
    await openNarrow(tester);
    await search(tester, 'бег');

    await leaveField(tester);

    expect(field, findsOneWidget);
    expect(hasKeyboard(tester), isFalse);
  });

  testWidgets('a wide window always has an unfocused field', (tester) async {
    setWindowSize(tester, desktopWindow);
    await openApp(tester);

    expect(find.descendant(of: find.byType(AppBar), matching: field), findsOne);
    expect(title, findsOneWidget);
    expect(back, findsNothing);
    expect(find.byTooltip('Search'), findsNothing);
    expect(hasKeyboard(tester), isFalse);
  });

  for (final width in [1280.0, 1920.0]) {
    testWidgets('centers the field in a $width window', (tester) async {
      setWindowSize(tester, Size(width, 800));
      await openApp(tester);

      final center = tester.getCenter(field);

      expect(center.dx, width / 2);
      expect(center.dy, tester.getCenter(find.byType(DrawerButton)).dy);
    }, variant: TargetPlatformVariant.desktop());
  }

  testWidgets('keeps the field beside the title in a small wide window', (
    tester,
  ) async {
    setWindowSize(tester, const Size(600, 800));
    await openApp(tester);

    expect(
      tester.getTopLeft(field).dx,
      greaterThan(tester.getTopRight(title).dx),
    );
    expect(tester.getTopRight(field).dx, lessThanOrEqualTo(600));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('resizing keeps the text and the results', (tester) async {
    setWindowSize(tester, desktopWindow);
    await openApp(tester);
    await tester.enterText(field, 'бег');
    await tester.pumpAndSettle();

    for (final window in [narrowWindow, desktopWindow]) {
      setWindowSize(tester, window);
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(field).controller!.text, 'бег');
      expect(run, findsOneWidget);
      expect(receive, findsNothing);
    }
  });

  testWidgets('adding a word clears the search', (tester) async {
    await openNarrow(tester);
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
    await openNarrow(tester);
    await search(tester, 'бег');

    Future<void> tapInDrawer(String item) async {
      await tester.tap(
        find.descendant(of: find.byType(Drawer), matching: find.text(item)),
      );
      await tester.pumpAndSettle();
    }

    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
    await tapInDrawer('Languages');
    await tapInDrawer('Français');

    expect(field, findsNothing);
    expect(find.text('No words found'), findsNothing);
  });
}
