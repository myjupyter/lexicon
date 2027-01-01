import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/model_responses.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakePracticeRepository repository;
  late FakeLanguageModel model;

  setUp(() => model = FakeLanguageModel());

  Future<void> open(WidgetTester tester, {String? apiKey = 'key'}) async {
    final words = FakeWordRepository([SavedWord(word: numberedWord(0))]);
    repository = FakePracticeRepository(words);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(words, repository),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(
          words: words,
          model: model,
          apiKey: apiKey,
        ),
        practice: fakePractice(repository),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Fill the gaps'), findsOneWidget);
    await tester.tap(find.text('Start').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  bool canStart(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Start').last)
      .enabled;

  testWidgets('lists the words while preparing', (tester) async {
    final response = Completer<String>();
    model.respond = (_) => response.future;
    await open(tester);

    expect(find.text('word0'), findsOneWidget);
    expect(find.text('Verb · бежать, бегать'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsWidgets);
    expect(canStart(tester), isFalse);

    response.complete(await gapResponse(model.messages.single));
    await tester.pumpAndSettle();

    expect(find.text('word0'), findsOneWidget);
    expect(canStart(tester), isTrue);
    await tap(tester, 'Start');
    expect(find.text('Say ___ now.'), findsOneWidget);
    expect(find.text('word0'), findsNothing);
  });

  testWidgets('offers to try again', (tester) async {
    model.respond = (_) async => throw const Network();
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text('Needs an internet connection'), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);

    model.respond = gapResponse;
    await tap(tester, 'Retry');

    expect(canStart(tester), isTrue);
  });

  testWidgets('asks for a key and opens the settings', (tester) async {
    await open(tester, apiKey: null);
    await tester.pumpAndSettle();

    expect(find.text('Set up AI to get sentences'), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);
    await tap(tester, 'Open settings');

    expect(find.text('AI model'), findsWidgets);
  });

  testWidgets('shows the translation and scores half', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tap(tester, 'Start');

    await tap(tester, 'Translation');
    expect(find.text('бежать, бегать'), findsOneWidget);
    expect(find.text('Translation'), findsNothing);
    await tester.enterText(find.byType(TextField), 'word0');
    await tap(tester, 'Check');

    expect(find.text('Say word0 now.'), findsOneWidget);
    expect(find.text('Она побежала к автобусу.'), findsOneWidget);
    expect(find.text('/wɜːd/'), findsOneWidget);
    expect(repository.events.single.result, ReviewResult.hinted);
  });

  testWidgets('offers the options of the model', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tap(tester, 'Start');

    await tap(tester, 'Choose an option');
    expect(find.byType(TextField), findsNothing);
    for (final option in ['word0', 'sat', 'ate', 'sang']) {
      expect(find.widgetWithText(OutlinedButton, option), findsOneWidget);
    }
    await tap(tester, 'sat');

    expect(find.text('Wrong choice'), findsOneWidget);
  });

  testWidgets('reveals the answer and sums up', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tap(tester, 'Start');

    await tap(tester, 'Show answer');
    await tap(tester, 'Next');
    await tap(tester, 'Show answer');
    await tap(tester, 'Next');

    expect(find.text('Session finished'), findsOneWidget);
    expect(find.text('Missed · 1'), findsOneWidget);
  });
}
