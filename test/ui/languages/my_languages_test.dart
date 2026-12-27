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
        key: UniqueKey(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: LanguageRepository(preferences),
        wordRepository: FakeWordRepository(),
        categoryRepository: FakeCategoryRepository(),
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

  Finder chip(String level) => find.widgetWithText(ChoiceChip, level);

  SwitchListTile plus(WidgetTester tester) =>
      tester.widget(find.byType(SwitchListTile));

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
    await tap(tester, row('English'));
    expect(plus(tester).onChanged, isNull);
  });

  testWidgets('shows a plus level with its description', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));

    await tap(tester, chip('A1'));
    await tap(tester, find.text('Plus'));

    expect(find.text('Above A1, not yet A2'), findsOneWidget);
    expect(
      find.text('You understand and use very simple phrases.'),
      findsOneWidget,
    );
    await closeSheet(tester);
    expect(inRow('English', 'A1+'), findsOneWidget);
  });

  testWidgets('has no plus above C2', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));
    await tap(tester, chip('B2'));
    await tap(tester, find.text('Plus'));

    await tap(tester, chip('C2'));

    expect(plus(tester).onChanged, isNull);
    expect(plus(tester).value, isFalse);
    expect(await levels(), {Language.en: LanguageLevel.c2});
  });

  testWidgets('keeps a level per language across a restart', (tester) async {
    await study({Language.en, Language.fr});
    await openScreen(tester);
    await tap(tester, row('English'));
    await tap(tester, chip('B1'));
    await tap(tester, find.text('Plus'));
    await closeSheet(tester);
    await tap(tester, row('Français'));
    await tap(tester, chip('A1'));
    await closeSheet(tester);

    await openScreen(tester);

    expect(inRow('English', 'B1+'), findsOneWidget);
    expect(inRow('Français', 'A1'), findsOneWidget);
  });

  testWidgets('clears the level on tapping it again', (tester) async {
    await study({Language.en});
    await openScreen(tester);
    await tap(tester, row('English'));
    await tap(tester, chip('A2'));

    await tap(tester, chip('A2'));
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
