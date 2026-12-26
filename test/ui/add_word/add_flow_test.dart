import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/analysis_result.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_sheet.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  const duplicateNotice = 'This word is already in your dictionary.';

  Future<void> addWord(
    WidgetTester tester,
    FakeAnalyzeWord analyzeWord,
    String input,
  ) async {
    await tester.pumpWidget(
      LexiconApp(
        settingsRepository: fakeSettings(),
        wordRepository: analyzeWord.repository,
        analyzeWord: analyzeWord,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), input);
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new word opens its details and joins the list', (
    tester,
  ) async {
    final analyzeWord = FakeAnalyzeWord()
      ..onAnalyze = (_) async => Analyzed(russianRun());

    await addWord(tester, analyzeWord, 'ran');

    expect(find.byType(AddWordSheet), findsNothing);
    expect(find.text('Entered as “ran”'), findsOneWidget);
    expect(find.text(duplicateNotice), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('run  /rʌn/'), findsOneWidget);
  });

  testWidgets('a duplicate opens the saved word with a notice', (tester) async {
    final analyzeWord = FakeAnalyzeWord(FakeWordRepository([russianRun()]))
      ..onAnalyze = (_) async => const AlreadySaved('run-id');

    await addWord(tester, analyzeWord, 'run');

    expect(find.text('Entered as “ran”'), findsOneWidget);
    expect(find.text(duplicateNotice), findsOneWidget);
    expect(analyzeWord.repository.words, hasLength(1));
  });
}
