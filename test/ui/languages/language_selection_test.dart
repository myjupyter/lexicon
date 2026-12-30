import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_selection.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/language_flag.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;

  setUp(() => preferences = FakePreferences());

  Future<void> openApp(WidgetTester tester) async {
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
        key: UniqueKey(),
        settingsRepository: fakeSettings(),
        languageRepository: LanguageRepository(preferences),
        wordRepository: FakeWordRepository(),
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
  }

  FilledButton continueButton(WidgetTester tester) =>
      tester.widget(find.widgetWithText(FilledButton, 'Continue'));

  testWidgets('cannot continue until a language is selected', (tester) async {
    await openApp(tester);

    expect(find.byType(LanguageFlag), findsNWidgets(2));
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(continueButton(tester).onPressed, isNull);

    await tester.tap(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pump();

    expect(continueButton(tester).onPressed, isNull);
  });

  testWidgets('marks a chosen language card', (tester) async {
    await openApp(tester);
    Color? colorOf(String name) =>
        tester.widget<FlatCard>(find.widgetWithText(FlatCard, name)).color;

    await tester.tap(find.text('English'));
    await tester.pump();
    final colors = Theme.of(tester.element(find.text('English'))).colorScheme;

    expect(colorOf('English'), colors.secondaryContainer);
    expect(colorOf('Français'), isNull);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('selects both languages and does not ask again', (tester) async {
    await openApp(tester);

    await tester.tap(find.text('Français'));
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(AddButton), findsOneWidget);
    expect(
      await LanguageRepository(preferences).selection(),
      const LanguageSelection(
        studied: [Language.en, Language.fr],
        active: Language.en,
      ),
    );

    await openApp(tester);

    expect(find.text('Continue'), findsNothing);
    expect(find.byType(AddButton), findsOneWidget);
  });
}
