import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/ui/lexicon_app.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

SavedWord verb(
  String lemma, {
  Language language = Language.en,
  GroupDetails? details,
  Map<String, List<String>>? conjugation,
  PipelineRun? run,
}) => SavedWord(
  word: Word(
    id: 'verb-id',
    enteredWord: lemma,
    lemma: lemma,
    studiedLanguage: language,
    nativeLanguage: Language.ru,
    groups: [
      WordGroup(
        partOfSpeech: PartOfSpeech.verb,
        transcription: '/x/',
        senses: const [runSense],
        details: details,
        conjugation: conjugation,
      ),
    ],
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
  run: run,
);

GroupDetails englishDetails({String type = 'irregular'}) => GroupDetails(
  attributes: {'type': type},
  forms: const {
    'past': WordForm(text: 'went'),
    'past_participle': WordForm(text: 'gone'),
    'third_person': WordForm(text: 'goes'),
    'ing': WordForm(text: 'going'),
  },
);

const frenchDetails = GroupDetails(
  attributes: {'auxiliary': 'avoir', 'pronominal': 'no'},
  forms: {'past_participle': WordForm(text: 'aimé')},
);

void main() {
  late FakeWordRepository words;
  late FakeWordQueue queue;

  Future<void> openWord(WidgetTester tester, SavedWord saved) async {
    words = FakeWordRepository([saved]);
    queue = FakeWordQueue(words);
    await tester.pumpWidget(
      LexiconApp(
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages([saved.word.studiedLanguage]),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(saved.word.headword));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openConjugation(WidgetTester tester, SavedWord saved) async {
    await openWord(tester, saved);
    await tester.tap(find.text('Conjugation'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('offers conjugation for a verb with forms', (tester) async {
    await openWord(tester, verb('go', details: englishDetails()));

    expect(find.text('Conjugation'), findsOneWidget);
    expect(queue.requestedConjugations, isEmpty);
  });

  testWidgets('offers no conjugation for a modal verb', (tester) async {
    await openWord(
      tester,
      verb('must', details: englishDetails(type: 'modal')),
    );

    expect(find.text('Conjugation'), findsNothing);
  });

  testWidgets('offers no conjugation without details', (tester) async {
    await openWord(tester, verb('go'));

    expect(find.text('Conjugation'), findsNothing);
  });

  testWidgets('shows every English tense without waiting', (tester) async {
    await openConjugation(tester, verb('go', details: englishDetails()));

    for (final text in [
      'Indicative',
      'Conditional',
      'Present simple',
      'she goes',
      'she has gone',
      'Conditional perfect continuous',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('shows a saved French conjugation', (tester) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        conjugation: const {
          'present': ['j\'aime', '', '', '', '', ''],
        },
      ),
    );

    for (final text in ['Présent', 'j\'aime', 'Passé composé', 'j\'ai aimé']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('shows progress until a French conjugation arrives', (
    tester,
  ) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(PipelineStatus.running, wordId: 'verb-id'),
      ),
    );

    expect(queue.requestedConjugations, [('verb-id', 0)]);
    expect(find.text('In progress'), findsOneWidget);

    words.replace(
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        conjugation: const {
          'present': ['j\'aime', '', '', '', '', ''],
        },
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('j\'aime'), findsOneWidget);
    expect(find.text('In progress'), findsNothing);
  });

  testWidgets('offers Retry after a failed conjugation', (tester) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(
          PipelineStatus.failed,
          wordId: 'verb-id',
          error: StepError.invalidOutput,
        ),
      ),
    );

    expect(
      find.text('Failed · The model returned an invalid response'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));

    expect(queue.retriedConjugationIds, ['verb-id']);
  });

  testWidgets('says that a conjugation waits for a connection', (tester) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(
          PipelineStatus.pending,
          wordId: 'verb-id',
          error: StepError.network,
        ),
      ),
    );

    expect(find.text('Waiting · Needs an internet connection'), findsOneWidget);
  });
}
