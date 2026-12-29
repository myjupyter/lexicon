import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;

  setUp(() => preferences = FakePreferences());

  Future<void> study(Set<Language> languages) =>
      LanguageRepository(preferences).choose(languages);

  Future<Map<Language, LanguageLevel>> levels() async =>
      (await LanguageRepository(preferences).selection()).levels;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        key: UniqueKey(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: LanguageRepository(preferences),
        wordRepository: FakeWordRepository(),
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Open navigation menu'));
    await tap(tester, find.text('Languages'));
    await tap(tester, find.text('Manage languages'));
  }

  Finder row(String language) => find.widgetWithText(ListTile, language);

  Finder inRow(String language, String text) =>
      find.descendant(of: row(language), matching: find.text(text));

  Finder wheel() => find.byType(ListWheelScrollView);

  Future<void> pick(WidgetTester tester, LanguageLevel? level) async {
    final controller =
        tester.widget<ListWheelScrollView>(wheel()).controller!
            as FixedExtentScrollController;
    final index = level == null ? 0 : level.index + 1;
    controller.animateToItem(
      index,
      duration: const Duration(milliseconds: 100),
      curve: Curves.linear,
    );
    await tester.pumpAndSettle();
  }

  Future<void> closeSheet(WidgetTester tester) =>
      tester.tapAt(const Offset(10, 10)).then((_) => tester.pumpAndSettle());

  Future<void> hide(WidgetTester tester, String language) async {
    await tap(tester, row(language));
    await tap(tester, find.text('Hide language'));
  }

  Future<void> add(WidgetTester tester, String language) async {
    await tap(tester, find.text('Add language'));
    await tap(tester, find.text(language));
    await tap(tester, find.text('Continue'));
  }

  testWidgets('offers to set a level that was never set', (tester) async {
    await study({Language.en});

    await openScreen(tester);

    expect(inRow('English', 'Set level'), findsOneWidget);
  });

  testWidgets('shows a plus level with its explanation', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));
    expect(find.text('Choose the level that fits you best.'), findsOneWidget);

    await pick(tester, LanguageLevel.a1Plus);

    expect(
      find.text('You can ask and answer simple questions about yourself.'),
      findsOneWidget,
    );
    await closeSheet(tester);
    expect(inRow('English', 'A1+'), findsOneWidget);
  });

  testWidgets('picks a level by dragging the wheel', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));

    await tester.drag(wheel(), const Offset(0, -80));
    await tester.pumpAndSettle();

    expect((await levels())[Language.en], isNotNull);
  });

  testWidgets('picks a level by tapping it', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));

    await tap(tester, find.text('A1+'));

    expect(await levels(), {Language.en: LanguageLevel.a1Plus});
  });

  testWidgets('keeps a level per language across a restart', (tester) async {
    await study({Language.en, Language.fr});
    await openScreen(tester);
    await tap(tester, row('English'));
    await pick(tester, LanguageLevel.b1Plus);
    await closeSheet(tester);
    await tap(tester, row('Français'));
    await pick(tester, LanguageLevel.a1);
    await closeSheet(tester);

    await openScreen(tester);

    expect(inRow('English', 'B1+'), findsOneWidget);
    expect(inRow('Français', 'A1'), findsOneWidget);
  });

  testWidgets('clears the level with Not set', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));
    await pick(tester, LanguageLevel.a2);

    await pick(tester, null);
    await closeSheet(tester);

    expect(inRow('English', 'Set level'), findsOneWidget);
    expect(await levels(), isEmpty);
  });

  testWidgets('hides the active language and adds it back', (tester) async {
    await study({Language.en, Language.fr});
    await LanguageRepository(preferences).activate(Language.fr);
    await LanguageRepository(preferences)
        .setLevel(Language.fr, LanguageLevel.a2);
    await openScreen(tester);
    expect(find.text('Add language'), findsNothing);

    await hide(tester, 'Français');

    expect(row('Français'), findsNothing);
    expect(
      (await LanguageRepository(preferences).selection()).active,
      Language.en,
    );

    await tap(tester, find.text('Add language'));
    expect(find.text('English'), findsNothing);
    await tap(tester, find.text('Français'));
    await tap(tester, find.text('Continue'));

    expect(inRow('Français', 'A2'), findsOneWidget);
    expect(find.text('Add language'), findsNothing);
  });

  testWidgets('adds a language not yet studied', (tester) async {
    await study({Language.fr});
    await openScreen(tester);

    await add(tester, 'English');

    expect(row('English'), findsOneWidget);
    expect(row('Français'), findsOneWidget);
  });

  testWidgets('cannot hide the last language', (tester) async {
    await study({Language.en});
    await openScreen(tester);

    await tap(tester, row('English'));

    expect(
      tester
          .widget<ButtonStyleButton>(
            find.ancestor(
              of: find.text('Hide language'),
              matching: find.bySubtype<ButtonStyleButton>(),
            ),
          )
          .onPressed,
      isNull,
    );
  });
}
