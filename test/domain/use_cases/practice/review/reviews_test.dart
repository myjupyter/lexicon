import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_check.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';

import '../../../../../testing/fakes.dart';
import '../../../../../testing/memory_pipeline_store.dart';
import '../../../../../testing/sample_words.dart';

class StuckHandler implements StepHandler {
  final gate = Completer<StepResult>();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) => gate.future;

  @override
  RetryPolicy retryPolicyFor(StepError error) => const RetryPolicy();
}

void main() {
  late MemoryPipelineStore store;
  late FakePracticeRepository repository;
  late Reviews reviews;

  setUp(() {
    store = MemoryPipelineStore();
    final words = FakeWordRepository([SavedWord(word: numberedWord(0))]);
    repository = FakePracticeRepository(words);
    reviews = fakeReviews(words, repository, store);
  });

  String typed(String text) => CardInput(
    CardAction.typed,
    mode: PracticeMode.portion,
    senseId: 'word-0-sense',
    text: text,
  ).encode();

  Future<String> open() => reviews.open('word-0', ExerciseType.cards);

  List<String> kindsOf(String runId) => [
    for (final step in store.steps[runId]!) step.kind,
  ];

  test('waits for the answer as a manual step', () async {
    final runId = await open();

    expect(store.runs[runId]!.status, PipelineStatus.needsInput);
    expect(kindsOf(runId), [answerStep]);
    expect(repository.events, isEmpty);
  });

  test('checks and scores a right answer', () async {
    final runId = await open();

    final outcome = await reviews.answer(runId, typed('word0'));

    expect((outcome as ReviewScored).result, ReviewResult.typed);
    expect(kindsOf(runId), [answerStep, checkStep, scoreStep]);
    expect(repository.events.single.result, ReviewResult.typed);
  });

  test('asks again in the same run after a wrong answer', () async {
    final runId = await open();

    expect(await reviews.answer(runId, typed('wrong')), isA<ReviewRejected>());
    await reviews.answer(runId, typed('word0'));

    expect(kindsOf(runId), [
      answerStep,
      checkStep,
      answerStep,
      checkStep,
      scoreStep,
    ]);
    expect(repository.events, hasLength(1));
  });

  test('does not wait for the queue of added words', () async {
    final stuck = StuckHandler();
    final other = PipelineWorker(
      store: store,
      pipelines: [
        PipelineDefinition(
          type: enrichPipeline,
          subjectType: wordSubjectType,
          firstSteps: const [NewStep('classify')],
          handlers: {'classify': stuck},
        ),
      ],
      scope: RunScope.except(reviewTypes),
    );
    await store.insertRun(
      PipelineRun(
        id: 'enrich',
        subject: const Subject(wordSubjectType, 'word-0'),
        type: enrichPipeline,
        createdAt: DateTime(2000),
      ),
      const [NewStep('classify')],
    );
    final draining = other.wake();

    final runId = await open();
    final outcome = await reviews.answer(runId, typed('word0'));

    expect(outcome, isA<ReviewScored>());
    expect(store.runs['enrich']!.status, PipelineStatus.running);
    stuck.gate.complete(const StepSucceeded());
    await draining;
  });
}
