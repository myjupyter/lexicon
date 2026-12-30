import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/ui/languages/widgets/my_languages_screen.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';
import '../../../testing/window.dart';

void main() {
  late LanguageRepository languages;

  Future<void> openApp(WidgetTester tester, Size size) async {
    setWindowSize(tester, size);
    languages = fakeLanguages(const [Language.en, Language.fr]);
    final categories = FakeCategoryRepository();
    final words = FakeWordRepository([englishReceive()], categories);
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
        wordRepository: words,
        categoryRepository: categories,
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final (name, size) in [
    ('a narrow window', narrowWindow),
    ('a wide window', desktopWindow),
  ]) {
    testWidgets('opens Manage languages on $name', (tester) async {
      await openApp(tester, size);

      await tapAndSettle(tester, find.byTooltip('Change language'));
      await tapAndSettle(tester, find.text('Manage languages'));

      expect(find.byType(MyLanguagesScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Manage languages'), findsNothing);
    });
  }

  for (final (name, size, isSheet) in [
    ('a sheet on a narrow window', narrowWindow, true),
    ('a menu on a wide window', desktopWindow, false),
  ]) {
    testWidgets('switches the language from $name', (tester) async {
      await openApp(tester, size);

      await tapAndSettle(tester, find.byTooltip('Change language'));
      expect(find.byType(BottomSheet), isSheet ? findsOneWidget : findsNothing);
      expect(find.text('1 word'), findsOneWidget);
      expect(find.text('0 words'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.textContaining('Add language'), findsNothing);

      await tapAndSettle(tester, find.text('Français'));

      expect((await languages.selection()).active, Language.fr);
      expect(find.text('Français'), findsOneWidget);
      expect(find.textContaining('receive  /'), findsNothing);
    });
  }
}
