import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/categories/widgets/category_window.dart';
import 'package:lexicon/ui/categories/widgets/category_dialog.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

SavedWord frenchPain() => SavedWord(
  word: Word(
    id: 'pain-id',
    enteredWord: 'pain',
    studiedLanguage: Language.fr,
    nativeLanguage: Language.ru,
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
);

void main() {
  late LanguageRepository languages;

  Future<void> openApp(WidgetTester tester) async {
    languages = fakeLanguages([Language.en, Language.fr]);
    final categories = FakeCategoryRepository(
      categories: const [
        Category(id: 'travel', name: 'Travel'),
        Category(id: 'cuisine', name: 'Cuisine'),
      ],
      languages: {'cuisine': Language.fr},
      assignments: {
        'run-id': {'travel'},
      },
    );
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
        languageRepository: languages,
        wordRepository: FakeWordRepository([
          russianRun(),
          frenchPain(),
        ], categories),
        categoryRepository: categories,
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  Future<void> tapInDrawer(WidgetTester tester, String item) async {
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text(item)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String item) async {
    await openDrawer(tester);
    await tapInDrawer(tester, item);
  }

  Future<void> switchTo(WidgetTester tester, String language) async {
    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(language).last);
    await tester.pumpAndSettle();
  }

  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  testWidgets('leaves languages to the switcher', (tester) async {
    await openApp(tester);
    await openDrawer(tester);

    expect(find.text('Languages'), findsNothing);
    expect(find.text('Manage languages'), findsNothing);
  });

  testWidgets('switches the list and the add flow to a language', (
    tester,
  ) async {
    await openApp(tester);
    expect(title('English'), findsOneWidget);
    expect(find.textContaining('run  /rʌn/'), findsOneWidget);
    expect(find.text('pain'), findsNothing);

    await switchTo(tester, 'Français');

    expect(title('Français'), findsOneWidget);
    expect(find.text('pain'), findsOneWidget);
    expect(find.textContaining('run  /rʌn/'), findsNothing);
    expect((await languages.selection()).active, Language.fr);

    await tester.tap(find.byType(AddButton));
    await tester.pumpAndSettle();
    expect(find.text('Add to Français'), findsOneWidget);
  });

  testWidgets('switching resets the category filter', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Cuisine'), findsNothing);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Travel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show words'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Travel'), findsOneWidget);

    await switchTo(tester, 'Français');

    expect(find.widgetWithText(ChoiceChip, 'Travel'), findsNothing);
    expect(find.text('pain'), findsOneWidget);
    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'Cuisine'), findsOneWidget);
    expect(find.text('Travel'), findsNothing);
  });

  testWidgets('the category window follows the language', (tester) async {
    Finder inWindow(String text) => find.descendant(
      of: find.byType(CategoryWindow),
      matching: find.text(text),
    );
    await openApp(tester);
    await switchTo(tester, 'Français');

    await tester.tap(find.text('pain'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();
    expect(inWindow('Cuisine'), findsOneWidget);
    expect(inWindow('Travel'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(inWindow('Cuisine'), findsOneWidget);
    expect(inWindow('Travel'), findsNothing);

    await tester.tap(find.text('New category'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(CategoryDialog),
        matching: find.byType(TextField),
      ),
      'Travel',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('This name is taken.'), findsNothing);
    expect(inWindow('✈️ Travel'), findsOneWidget);
  });

  testWidgets('hides the active language through Manage languages', (
    tester,
  ) async {
    await openApp(tester);
    await switchTo(tester, 'Français');

    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage languages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide language'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(title('English'), findsOneWidget);
    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();
    expect(find.text('Français'), findsNothing);
  });

  testWidgets('returns to the word list', (tester) async {
    await openApp(tester);

    await choose(tester, 'Dictionary');

    expect(find.byType(Drawer), findsNothing);
    expect(title('English'), findsOneWidget);
  });

  testWidgets('leads from practice back to the word list', (tester) async {
    await openApp(tester);
    await choose(tester, 'Practice');
    expect(find.byType(BackButton), findsNothing);

    await choose(tester, 'Dictionary');

    expect(title('English'), findsOneWidget);
    expect(title('Practice'), findsNothing);
  });

  testWidgets('opens the drawer by an edge swipe on practice', (tester) async {
    await openApp(tester);
    await choose(tester, 'Practice');

    await tester.dragFrom(const Offset(5, 300), const Offset(300, 0));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
    expect(title('Practice'), findsOneWidget);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('opens settings', (tester) async {
    await openApp(tester);

    await choose(tester, 'Settings');

    expect(find.text('Native language'), findsOneWidget);
  });
}
