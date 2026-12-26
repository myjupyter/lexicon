import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';

void main() {
  late PipelineRepository pipeline;
  late WordRepository words;

  setUp(() {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    pipeline = PipelineRepository(database);
    words = WordRepository(database);
  });

  Word word(
    String id, {
    String? entered,
    String? lemma,
    Language language = Language.en,
    int minute = 0,
  }) => Word(
    id: id,
    enteredWord: entered ?? id,
    lemma: lemma,
    studiedLanguage: language,
    nativeLanguage: Language.ru,
    modelId: 'test-model',
    createdAt: DateTime(2026, 1, 1, 0, minute),
  );

  PipelineRun run(String wordId, {int minute = 0}) => PipelineRun(
    id: 'run-$wordId',
    subject: Subject('word', wordId),
    type: 'enrich',
    createdAt: DateTime(2026, 1, 1, 0, minute),
  );

  Future<void> add(String id, {int minute = 0}) async {
    await words.insertWord(word(id, minute: minute));
    await pipeline.insertRun(run(id, minute: minute), const [
      NewStep('classify'),
    ]);
  }

  test('stores a word with its groups', () async {
    final filled = word('a', entered: 'ran', lemma: 'run').copyWith(
      groups: const [
        WordGroup(
          partOfSpeech: PartOfSpeech.verb,
          transcription: '/rʌn/',
          senses: [WordSense(meaning: 'm', grammar: '', examples: [])],
        ),
      ],
    );
    await words.insertWord(word('a', entered: 'ran'));

    await words.updateWord(filled);

    expect(await words.findWord('a'), filled);
    expect(await words.findWord('missing'), isNull);
  });

  test('finds other words by input or lemma', () async {
    await words.insertWord(word('a', entered: 'Ran', lemma: 'Run'));
    await words.insertWord(word('b', entered: 'record'));

    expect(await words.findIdByInput('RUN', language: Language.en), 'a');
    expect(await words.findIdByInput('ran', language: Language.en), 'a');
    expect(await words.findIdByInput('record', language: Language.en), 'b');
    expect(
      await words.findIdByInput(
        'record',
        language: Language.en,
        excludingId: 'b',
      ),
      isNull,
    );
    expect(
      await words.findIdByLemma('run', language: Language.en, excludingId: 'b'),
      'a',
    );
    expect(
      await words.findIdByLemma('run', language: Language.en, excludingId: 'a'),
      isNull,
    );
    expect(
      await words.findIdByLemma(
        'record',
        language: Language.en,
        excludingId: 'a',
      ),
      isNull,
    );
  });

  test('keeps the same spelling apart in each language', () async {
    await words.insertWord(word('a', entered: 'pain', lemma: 'pain'));
    await words.insertWord(
      word('b', entered: 'pain', lemma: 'pain', language: Language.fr),
    );

    expect(await words.findIdByInput('pain', language: Language.en), 'a');
    expect(await words.findIdByInput('pain', language: Language.fr), 'b');
    expect(
      await words.findIdByLemma('pain', language: Language.fr, excludingId: ''),
      'b',
    );
    final french = await words.watchNewestFirst(language: Language.fr).first;
    expect(french.map((saved) => saved.word.id), ['b']);
    expect(await words.watchCount(Language.fr).first, 1);
  });

  test('matches accented capitals and either apostrophe', () async {
    await words.insertWord(word('a', entered: 'école', language: Language.fr));
    await words.insertWord(
      word('b', entered: 'aujourd’hui', language: Language.fr),
    );

    expect(await words.findIdByInput('École', language: Language.fr), 'a');
    expect(
      await words.findIdByInput("Aujourd'hui", language: Language.fr),
      'b',
    );
  });

  test('prefers a lemma match over an entered word match', () async {
    await words.insertWord(word('see', entered: 'saw', lemma: 'see'));
    await words.insertWord(word('saw', entered: 'sawing', lemma: 'saw'));

    expect(await words.findIdByInput('saw', language: Language.en), 'saw');
  });

  test('returns the oldest pending run and its steps in order', () async {
    await add('b', minute: 2);
    await add('a', minute: 1);
    await pipeline.appendSteps('run-a', const [
      NewStep('group', argument: '0'),
      NewStep('group', argument: '1'),
    ]);

    expect(await pipeline.nextPendingRun(), run('a', minute: 1));
    expect((await pipeline.stepsOf('run-a')).map((step) => step.argument), [
      null,
      '0',
      '1',
    ]);
    expect(
      await pipeline.findRunForSubject(const Subject('word', 'b'), 'enrich'),
      run('b', minute: 2),
    );
  });

  test('returns a priority run before older ones', () async {
    await add('old', minute: 1);
    await words.insertWord(word('urgent'));
    await pipeline.insertRun(
      PipelineRun(
        id: 'run-urgent',
        subject: const Subject('word', 'urgent'),
        type: 'conjugate',
        createdAt: DateTime(2026, 1, 1, 0, 5),
        priority: 1,
      ),
      const [NewStep('conjugate', argument: '0')],
    );

    final next = (await pipeline.nextPendingRun())!;

    expect(next.id, 'run-urgent');
    expect(next.priority, 1);
  });

  test('skips runs of held lanes', () async {
    await add('english', minute: 2);
    await words.insertWord(word('french'));
    await pipeline.insertRun(
      PipelineRun(
        id: 'run-french',
        subject: const Subject('word', 'french'),
        type: 'enrich',
        createdAt: DateTime(2026),
        lane: 'fr',
      ),
      const [NewStep('classify')],
    );

    expect((await pipeline.nextPendingRun())!.id, 'run-french');
    expect(
      (await pipeline.nextPendingRun(heldLanes: {'fr'}))!.id,
      'run-english',
    );
    expect((await pipeline.findRun('run-french'))!.lane, 'fr');
  });

  test('recovers interrupted work and resets attempts', () async {
    await add('a');
    final step = (await pipeline.stepsOf('run-a')).single;
    await pipeline.updateRun(run('a').withStatus(PipelineStatus.running));
    await pipeline.updateStep(
      step.withOutcome(
        PipelineStatus.running,
        error: StepError.network,
        attempts: 2,
        nextAttemptAt: DateTime(2026, 2),
      ),
    );

    await pipeline.recoverInterrupted();
    await pipeline.resetAttempts();

    expect(await pipeline.findRun('run-a'), run('a'));
    final recovered = (await pipeline.stepsOf('run-a')).single;
    expect(recovered.status, PipelineStatus.pending);
    expect(recovered.error, StepError.network);
    expect(recovered.attempts, 0);
    expect(recovered.nextAttemptAt, isNull);
  });

  test('takes, recovers and resets only the asked run types', () async {
    await add('a');
    await pipeline.insertRun(
      PipelineRun(
        id: 'review',
        subject: const Subject('word', 'a'),
        type: 'review_cards',
        createdAt: DateTime(2027),
      ),
      const [NewStep('check')],
    );
    for (final runId in ['run-a', 'review']) {
      final step = (await pipeline.stepsOf(runId)).single;
      await pipeline.updateStep(
        step.withOutcome(PipelineStatus.running, attempts: 2),
      );
    }

    const reviews = RunScope.only({'review_cards'});
    expect((await pipeline.nextPendingRun(scope: reviews))!.id, 'review');
    await pipeline.recoverInterrupted(scope: reviews);
    await pipeline.resetAttempts(scope: reviews);

    final review = (await pipeline.stepsOf('review')).single;
    expect((review.status, review.attempts), (PipelineStatus.pending, 0));
    final other = (await pipeline.stepsOf('run-a')).single;
    expect((other.status, other.attempts), (PipelineStatus.running, 2));
  });

  test('rolls a failed step completion back as a whole', () async {
    await add('a');

    await expectLater(
      pipeline.transaction(() async {
        await words.updateWord(word('a', lemma: 'a'));
        await pipeline.appendSteps('run-a', const [NewStep('group')]);
        throw StateError('boom');
      }),
      throwsStateError,
    );

    expect((await words.findWord('a'))!.lemma, isNull);
    expect(await pipeline.stepsOf('run-a'), hasLength(1));
  });

  test('watches words with their runs, newest first', () async {
    await add('a', minute: 1);
    final listed = <List<SavedWord>>[];
    final subscription = words
        .watchNewestFirst(language: Language.en)
        .listen(listed.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await add('b', minute: 2);
    await pumpEventQueue();
    await pipeline.updateRun(
      run('a', minute: 1).withStatus(PipelineStatus.failed),
    );
    await pumpEventQueue();

    expect(listed.last.map((saved) => saved.word.id), ['b', 'a']);
    expect(listed.last.last.run!.status, PipelineStatus.failed);
  });

  test('rejects a second word with the same lemma', () async {
    await words.insertWord(word('a', lemma: 'run'));

    await expectLater(
      words.insertWord(word('b', lemma: 'RUN')),
      throwsA(isA<SqliteException>()),
    );
  });

  PipelineRun otherRun(String id, String type) => PipelineRun(
    id: id,
    subject: const Subject('word', 'a'),
    type: type,
    createdAt: DateTime(2026),
  );

  test('keeps one run per subject and pipeline type', () async {
    await add('a');
    await pipeline.insertRun(otherRun('other', 'other'), const [
      NewStep('first'),
    ]);

    await pipeline.insertRun(otherRun('again', 'enrich'), const [
      NewStep('classify'),
    ]);

    const subject = Subject('word', 'a');
    expect((await pipeline.findRunForSubject(subject, 'enrich'))!.id, 'again');
    expect((await pipeline.findRunForSubject(subject, 'other'))!.id, 'other');
    expect(await pipeline.findRun('run-a'), isNull);
    expect(await pipeline.stepsOf('run-a'), isEmpty);
  });

  test('shows a word once, with the state of its enrichment', () async {
    await add('a');
    await pipeline.insertRun(otherRun('other', 'other'), const [
      NewStep('first'),
    ]);

    final listed = await words.watchNewestFirst(language: Language.en).first;

    expect(listed.single.run, run('a'));
  });

  test('deleting a word deletes only its runs and their steps', () async {
    await add('a');
    await add('b');
    await pipeline.insertRun(otherRun('other', 'other'), const [
      NewStep('first'),
    ]);
    await pipeline.insertRun(
      PipelineRun(
        id: 'category',
        subject: const Subject('category', 'a'),
        type: 'other',
        createdAt: DateTime(2026),
      ),
      const [NewStep('first')],
    );

    await words.delete('a');

    expect(await pipeline.findRun('run-a'), isNull);
    expect(await pipeline.findRun('other'), isNull);
    expect(await pipeline.stepsOf('run-a'), isEmpty);
    expect(await pipeline.stepsOf('other'), isEmpty);
    expect(await pipeline.findRun('run-b'), isNotNull);
    expect(await pipeline.findRun('category'), isNotNull);
  });

  test('watching a deleted word reports nothing', () async {
    await add('a');
    final seen = <SavedWord?>[];
    final subscription = words.watchWord('a').listen(seen.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await words.delete('a');
    await pumpEventQueue();

    expect(seen.first!.run, run('a'));
    expect(seen.last, isNull);
  });
}
