import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';

import '../../../../testing/memory_pipeline_store.dart';

const serverDelays = RetryPolicy(
  maxAttempts: 4,
  backoff: Backoff.exponential,
  baseDelay: Duration(seconds: 5),
);

class FakeHandler implements StepHandler {
  final calls = <String>[];
  RetryPolicy policy = const RetryPolicy();
  FutureOr<StepResult> Function(PipelineRun run, PipelineStep step) onExecute =
      (_, _) => const StepSucceeded();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    calls.add('${run.id}:${step.kind}${step.argument ?? ''}');
    return onExecute(run, step);
  }

  @override
  RetryPolicy retryPolicyFor(StepError error) => policy;
}

PipelineDefinition definition(
  String type,
  String subjectType,
  Map<String, StepHandler> handlers,
) => PipelineDefinition(
  type: type,
  subjectType: subjectType,
  firstSteps: const [NewStep('first')],
  handlers: handlers,
);

void main() {
  late MemoryPipelineStore store;
  late FakeHandler handler;
  late FakeHandler otherHandler;
  late PipelineWorker worker;
  late DateTime Function() now;
  var added = 0;
  var heldLanes = <String>{};

  setUp(() {
    heldLanes = {};
    store = MemoryPipelineStore();
    handler = FakeHandler();
    otherHandler = FakeHandler();
    now = () => DateTime(2026);
    worker = PipelineWorker(
      store: store,
      pipelines: [
        definition('test', 'word', {'first': handler, 'next': handler}),
        definition('other', 'category', {'first': otherHandler}),
      ],
      now: () => now(),
      heldLanes: () async => heldLanes,
    );
    addTearDown(worker.dispose);
  });

  Future<void> add(String id, {String? lane}) => store.insertRun(
    PipelineRun(
      id: id,
      lane: lane,
      subject: Subject('word', id),
      type: 'test',
      createdAt: DateTime(2026).add(Duration(seconds: added++)),
    ),
    const [NewStep('first')],
  );

  PipelineStatus statusOf(String id) => store.runs[id]!.status;

  void withFakeTime(void Function(FakeAsync async) body) => fakeAsync((async) {
    now = () => DateTime(2026).add(async.elapsed);
    body(async);
  });

  group('held lanes', () {
    test('runs other lanes and leaves held runs waiting', () async {
      await add('french', lane: 'fr');
      await add('english', lane: 'en');
      await add('unlaned');
      heldLanes = {'fr'};

      await worker.wake();

      expect(handler.calls, ['english:first', 'unlaned:first']);
      expect(statusOf('french'), PipelineStatus.pending);

      heldLanes = {};
      await worker.wake();

      expect(handler.calls.last, 'french:first');
      expect(statusOf('french'), PipelineStatus.done);
    });

    test('saves the running step when its lane is held', () async {
      await add('french', lane: 'fr');
      handler.onExecute = (_, _) {
        heldLanes = {'fr'};
        return const StepSucceeded(newSteps: [NewStep('next')]);
      };

      await worker.wake();

      expect(handler.calls, ['french:first']);
      expect(store.steps['french']!.map((step) => step.status), [
        PipelineStatus.done,
        PipelineStatus.pending,
      ]);
      expect(statusOf('french'), PipelineStatus.pending);
      expect(store.runs['french']!.lane, 'fr');
    });

    test('keeps attempts and delays of a held run', () {
      withFakeTime((async) {
        handler.policy = serverDelays;
        handler.onExecute = (_, _) => const QueueFailure(StepError.serverError);
        add('french', lane: 'fr');
        worker.wake();
        async.flushMicrotasks();

        heldLanes = {'fr'};
        worker.wake();
        async.elapse(const Duration(minutes: 1));
        expect(handler.calls, hasLength(1));
        final held = store.steps['french']!.single;
        expect(held.attempts, 1);
        expect(held.nextAttemptAt, isNotNull);

        heldLanes = {};
        handler.onExecute = (_, _) => const StepSucceeded();
        worker.wake();
        async.flushMicrotasks();

        expect(statusOf('french'), PipelineStatus.done);
      });
    });
  });

  group('order', () {
    test('runs the oldest word first, one step at a time', () async {
      await add('a');
      await add('b');
      var running = 0;
      handler.onExecute = (run, step) async {
        expect(++running, 1);
        await Future<void>.delayed(Duration.zero);
        running--;
        return const StepSucceeded();
      };

      await worker.wake();

      expect(handler.calls, ['a:first', 'b:first']);
      expect(statusOf('a'), PipelineStatus.done);
      expect(statusOf('b'), PipelineStatus.done);
    });

    test('finishes appended steps before the next word', () async {
      await add('a');
      await add('b');
      handler.onExecute = (run, step) => step.kind == 'first'
          ? const StepSucceeded(
              newSteps: [
                NewStep('next', argument: '0'),
                NewStep('next', argument: '1'),
              ],
            )
          : const StepSucceeded();

      await worker.wake();

      expect(handler.calls, [
        'a:first',
        'a:next0',
        'a:next1',
        'b:first',
        'b:next0',
        'b:next1',
      ]);
    });

    test('applies the content of a successful step', () async {
      await add('a');
      var writes = 0;
      handler.onExecute = (_, _) => StepSucceeded(write: () async => writes++);

      await worker.wake();

      expect(writes, 1);
    });

    test('remembers a wake that arrives while busy', () async {
      await add('a');
      final gate = Completer<void>();
      handler.onExecute = (run, _) async {
        if (run.id == 'a') await gate.future;
        return const StepSucceeded();
      };

      final first = worker.wake();
      await pumpEventQueue();
      await add('b');
      final second = worker.wake();
      gate.complete();
      await Future.wait([first, second]);

      expect(handler.calls, ['a:first', 'b:first']);
    });
  });

  group('pipelines', () {
    Future<void> addForCategory(String id, {String type = 'other'}) =>
        store.insertRun(
          PipelineRun(
            id: id,
            subject: Subject('category', id),
            type: type,
            createdAt: DateTime(2026),
          ),
          const [NewStep('first')],
        );

    test('runs a non-word subject with its own handlers', () async {
      await addForCategory('c');
      Subject? subject;
      otherHandler.onExecute = (run, _) {
        subject = run.subject;
        return const StepSucceeded();
      };

      await worker.wake();

      expect(subject, const Subject('category', 'c'));
      expect(otherHandler.calls, ['c:first']);
      expect(handler.calls, isEmpty);
      expect(statusOf('c'), PipelineStatus.done);
    });

    test('an unknown pipeline fails only its run', () async {
      await addForCategory('c', type: 'unknown');
      await add('a');
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      addTearDown(() => FlutterError.onError = previous);

      await worker.wake();

      expect(store.runs['c']!.error, StepError.unexpected);
      expect(statusOf('c'), PipelineStatus.failed);
      expect(statusOf('a'), PipelineStatus.done);
    });
  });

  group('retry', () {
    List<int> attemptTimes(StepResult result, RetryPolicy policy) {
      final seconds = <int>[];
      withFakeTime((async) {
        handler.policy = policy;
        handler.onExecute = (_, _) {
          seconds.add(async.elapsed.inSeconds);
          return result;
        };
        add('a');
        worker.wake();
        async.elapse(const Duration(hours: 1));
      });
      return seconds;
    }

    test('waits longer each time and then pauses', () {
      final times = attemptTimes(
        const QueueFailure(StepError.serverError),
        serverDelays,
      );

      expect(times, [0, 5, 15, 35]);
      expect(statusOf('a'), PipelineStatus.pending);
      expect(worker.pause, StepError.serverError);
    });

    test('grows linearly for a rate limit', () {
      final times = attemptTimes(
        const QueueFailure(StepError.rateLimited),
        const RetryPolicy(
          maxAttempts: 4,
          backoff: Backoff.linear,
          baseDelay: Duration(seconds: 60),
        ),
      );

      expect(times, [0, 60, 180, 360]);
    });

    test('makes a single attempt without a retry policy', () {
      final times = attemptTimes(
        const QueueFailure(StepError.invalidKey),
        const RetryPolicy(),
      );

      expect(times, [0]);
      expect(worker.pause, StepError.invalidKey);
    });

    test('keeps the delay when another word is added', () {
      withFakeTime((async) {
        handler.policy = serverDelays;
        handler.onExecute = (_, _) => const QueueFailure(StepError.serverError);
        add('a');
        worker.wake();
        async.elapse(const Duration(seconds: 2));
        add('b');
        worker.wake();
        async.flushMicrotasks();

        expect(handler.calls, ['a:first']);
        expect(worker.pause, isNull);
        async.elapse(const Duration(seconds: 3));
        expect(handler.calls, ['a:first', 'a:first']);
      });
    });

    test('starts over when resumed', () {
      withFakeTime((async) {
        handler.policy = serverDelays;
        handler.onExecute = (_, _) => const QueueFailure(StepError.serverError);
        add('a');
        worker.wake();
        async.elapse(const Duration(seconds: 2));

        worker.resume();
        async.flushMicrotasks();

        expect(handler.calls, ['a:first', 'a:first']);
        expect(store.steps['a']!.single.attempts, 1);
      });
    });

    test('does not count attempts made before a resume', () {
      withFakeTime((async) {
        handler.policy = serverDelays;
        final gate = Completer<StepResult>();
        handler.onExecute = (_, _) => gate.future;
        add('a');
        worker.wake();
        async.flushMicrotasks();

        worker.resume();
        async.flushMicrotasks();
        gate.complete(const QueueFailure(StepError.serverError));
        async.flushMicrotasks();

        expect(store.steps['a']!.single.attempts, 1);
      });
    });
  });

  group('failures', () {
    test('a word failure moves on to the next word', () async {
      await add('a');
      await add('b');
      handler.onExecute = (run, _) => run.id == 'a'
          ? const WordFailure(StepError.blocked)
          : const StepSucceeded();

      await worker.wake();

      expect(statusOf('a'), PipelineStatus.failed);
      expect(store.runs['a']!.error, StepError.blocked);
      expect(statusOf('b'), PipelineStatus.done);
      expect(worker.pause, isNull);
    });

    test('a word failure is retried up to its limit first', () async {
      await add('a');
      handler.policy = const RetryPolicy(maxAttempts: 2);
      handler.onExecute = (_, _) => const WordFailure(StepError.invalidOutput);

      await worker.wake();

      expect(handler.calls, ['a:first', 'a:first']);
      expect(statusOf('a'), PipelineStatus.failed);
    });

    test('a queue failure leaves every word waiting', () async {
      await add('a');
      await add('b');
      handler.onExecute = (_, _) => const QueueFailure(StepError.network);
      final pauses = <StepError?>[];
      worker.pauseChanges.listen(pauses.add);

      await worker.wake();
      await pumpEventQueue();

      expect(handler.calls, ['a:first']);
      expect(statusOf('a'), PipelineStatus.pending);
      expect(statusOf('b'), PipelineStatus.pending);
      expect(store.runs['a']!.error, StepError.network);
      expect(pauses, [StepError.network]);
    });

    test('a later wake tries a paused word again', () async {
      await add('a');
      handler.onExecute = (_, _) => const QueueFailure(StepError.network);
      await worker.wake();
      handler.onExecute = (_, _) => const StepSucceeded();

      await worker.wake();

      expect(statusOf('a'), PipelineStatus.done);
      expect(store.runs['a']!.error, isNull);
      expect(worker.pause, isNull);
    });

    test('an unexpected error fails only that word', () async {
      await add('a');
      await add('b');
      handler.onExecute = (run, _) =>
          run.id == 'a' ? throw StateError('boom') : const StepSucceeded();
      final reported = <Object>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => reported.add(details.exception);
      addTearDown(() => FlutterError.onError = previous);

      await worker.wake();

      expect(reported, [isStateError]);
      expect(store.runs['a']!.error, StepError.unexpected);
      expect(statusOf('b'), PipelineStatus.done);
    });

    test('needs input stops the word and keeps the suggestion', () async {
      await add('a');
      handler.onExecute = (_, _) =>
          const StepNeedsInput(StepError.misspelled, suggestion: 'receive');

      await worker.wake();

      expect(statusOf('a'), PipelineStatus.needsInput);
      expect(store.runs['a']!.suggestion, 'receive');
    });

    test('start runs an interrupted step again', () async {
      await add('a');
      store.runs['a'] = store.runs['a']!.withStatus(PipelineStatus.running);
      store.steps['a']![0] = store.steps['a']![0].withOutcome(
        PipelineStatus.running,
      );

      await worker.start();

      expect(handler.calls, ['a:first']);
      expect(statusOf('a'), PipelineStatus.done);
    });

    test('a discarded run is removed after its write', () async {
      await add('a');
      var writes = 0;
      handler.onExecute = (_, _) => StepDiscarded(write: () async => writes++);

      await worker.wake();

      expect(writes, 1);
      expect(store.runs, isEmpty);
    });

    test('results for a deleted word are not written', () async {
      await add('a');
      await add('b');
      var writes = 0;
      handler.onExecute = (run, _) async {
        if (run.id != 'a') return const StepSucceeded();
        await store.deleteRun('a');
        return StepSucceeded(write: () async => writes++);
      };

      await worker.wake();

      expect(writes, 0);
      expect(store.runs.keys, ['b']);
      expect(statusOf('b'), PipelineStatus.done);
    });
  });

  test('runs a priority run next, after the running request', () async {
    final gate = Completer<void>();
    handler.onExecute = (run, _) async {
      if (run.id == 'a') await gate.future;
      return const StepSucceeded();
    };
    await add('a');
    await add('b');

    final draining = worker.wake();
    await pumpEventQueue();
    await store.insertRun(
      PipelineRun(
        id: 'urgent',
        subject: const Subject('word', 'urgent'),
        type: 'test',
        createdAt: DateTime(2027),
        priority: 1,
      ),
      const [NewStep('first')],
    );
    gate.complete();
    await draining;

    expect(handler.calls, ['a:first', 'urgent:first', 'b:first']);
  });
}
