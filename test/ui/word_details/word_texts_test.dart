import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

WordContext met(String id, String text, {String? translation, int? sense}) =>
    WordContext(
      context: SourceContext(
        id: id,
        studiedLanguage: Language.en,
        nativeLanguage: Language.ru,
        text: text,
        translation: translation,
        createdAt: DateTime(2026),
      ),
      link: ContextLink(
        id: 'link-$id',
        wordId: 'run-id',
        contextId: id,
        spans: const [WordSpan(4, 8)],
        groupIndex: sense == null ? null : 0,
        senseIndex: sense,
        matched: true,
      ),
    );

void main() {
  const mark = 'Met in your text';
  const heading = 'From your texts';

  Future<void> openRun(WidgetTester tester, List<WordContext> texts) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final words = FakeWordRepository([twoSenseRun()]);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository({'run-id': texts}),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('run  /'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a whole text with the word highlighted', (tester) async {
    const text = 'She runs a shop. It is small. She likes it.';
    await openRun(tester, [
      met('one', text, translation: 'Она держит магазин.', sense: 1),
    ]);

    expect(find.text(heading), findsOneWidget);
    expect(find.text('Она держит магазин.'), findsOneWidget);
    final shown = tester.widget<RichText>(find.text(text, findRichText: true));
    final highlighted = <String>[];
    shown.text.visitChildren((span) {
      if (span case TextSpan(
        :final text?,
        style: TextStyle(backgroundColor: _?),
      )) {
        highlighted.add(text);
      }
      return true;
    });
    expect(highlighted, ['runs']);
    expect(find.text(mark), findsOneWidget);
    expect(
      find.ancestor(of: find.text(mark), matching: find.byType(Card)),
      findsOneWidget,
    );
  });

  testWidgets('styles a translation like an example translation', (
    tester,
  ) async {
    await openRun(tester, [
      met('one', 'She runs a shop.', translation: 'Она держит магазин.'),
    ]);

    final translation = find.text('Она держит магазин.');
    final theme = Theme.of(tester.element(translation));
    expect(
      tester.widget<Text>(translation).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );
  });

  testWidgets('shows only the text without a translation', (tester) async {
    await openRun(tester, [met('one', 'She runs a shop.')]);

    final card = find.ancestor(
      of: find.text('She runs a shop.', findRichText: true),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: card, matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  testWidgets('shows every text of a word', (tester) async {
    await openRun(tester, [
      met('new', 'She runs a shop.'),
      met('old', 'She runs home.'),
    ]);

    expect(find.text('She runs a shop.', findRichText: true), findsOneWidget);
    expect(find.text('She runs home.', findRichText: true), findsOneWidget);
    expect(find.text(mark), findsNothing);
  });

  testWidgets('shows no text section for a typed word', (tester) async {
    await openRun(tester, const []);

    expect(find.text(heading), findsNothing);
    expect(find.text(mark), findsNothing);
  });
}
