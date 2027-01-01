import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';

class PipelineWorker {
  PipelineWorker({
    required this._store,
    required List<PipelineDefinition> pipelines,
    this._now = DateTime.now,
    this._heldLanes = _holdNothing,
    this._scope = RunScope.all,
  }) : _pipelines = {for (final pipeline in pipelines) pipeline.type: pipeline};

  static Future<Set<String>> _holdNothing() async => const {};

  final PipelineStore _store;
  final Future<Set<String>> Function() _heldLanes;
  final RunScope _scope;
  final Map<String, PipelineDefinition> _pipelines;
  final DateTime Function() _now;
  final _pauseChanges = StreamController<StepError?>.broadcast();

  StepError? _pause;
  Timer? _timer;
  Future<void>? _draining;
  bool _wasWokenWhileBusy = false;
  bool _isDisposed = false;

  StepError? get pause => _pause;

  Stream<StepError?> get pauseChanges => _pauseChanges.stream;

  Future<void> start() async {
    await _store.recoverInterrupted(scope: _scope);
    await resume();
  }

  Future<void> resume() async {
    await _store.resetAttempts(scope: _scope);
    await wake();
  }

  Future<void> provide(String runId, String input) async {
    await _store.transaction(() async {
      final run = await _store.findRun(runId);
      if (run == null || run.status != PipelineStatus.needsInput) return;
      final step = await _firstUnfinishedStep(runId);
      if (step == null) return;
      await _store.updateStep(step.withArgument(input));
      await _store.updateRun(run.withStatus(PipelineStatus.pending));
    });
    await wake();
  }

  Future<void> wake() {
    if (_draining case final draining?) {
      _wasWokenWhileBusy = true;
      return draining;
    }
    return _draining = _drainUntilIdle();
  }

  Future<void> dispose() async {
    _isDisposed = true;
    _timer?.cancel();
    await _pauseChanges.close();
  }

  Future<void> _drainUntilIdle() async {
    try {
      do {
        _wasWokenWhileBusy = false;
        await _drain();
      } while (_wasWokenWhileBusy && !_isDisposed);
    } finally {
      _draining = null;
    }
  }

  Future<void> _drain() async {
    _timer?.cancel();
    while (!_isDisposed) {
      final run = await _store.nextPendingRun(
        heldLanes: await _heldLanes(),
        scope: _scope,
      );
      if (run == null) return _setPause(null);
      final step = await _firstUnfinishedStep(run.id);
      if (step == null) {
        await _store.transaction(() => _finish(run));
        continue;
      }
      final delay = step.nextAttemptAt?.difference(_now());
      if (delay != null && delay > Duration.zero) {
        _timer = Timer(delay, wake);
        return;
      }
      if (!await _runStep(run, step)) return;
    }
  }

  Future<PipelineStep?> _firstUnfinishedStep(String runId) async {
    final steps = await _store.stepsOf(runId);
    return steps
        .where((step) => step.status != PipelineStatus.done)
        .firstOrNull;
  }

  Future<bool> _runStep(PipelineRun run, PipelineStep step) async {
    await _store.transaction(() async {
      await _store.updateRun(
        run.withStatus(PipelineStatus.running, error: run.error),
      );
      await _store.updateStep(
        step.withOutcome(
          PipelineStatus.running,
          error: step.error,
          nextAttemptAt: step.nextAttemptAt,
        ),
      );
    });
    final handler = _pipelines[run.type]?.handlers[step.kind];
    final result = await _execute(handler, run, step);
    return _store.transaction(() => _record(handler, run, step, result));
  }

  Future<StepResult> _execute(
    StepHandler? handler,
    PipelineRun run,
    PipelineStep step,
  ) async {
    try {
      return await handler!.execute(run, step);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      return const WordFailure(StepError.unexpected);
    }
  }

  Future<bool> _record(
    StepHandler? handler,
    PipelineRun run,
    PipelineStep step,
    StepResult result,
  ) async {
    if (await _store.findRun(run.id) == null) return true;
    final current = (await _store.stepsOf(run.id))
        .firstWhere((saved) => saved.position == step.position);
    switch (result) {
      case StepSucceeded():
        await _recordSuccess(run, current, result);
      case StepNeedsInput(:final error, :final suggestion):
        await _store.updateStep(
          current.withOutcome(PipelineStatus.needsInput, error: error),
        );
        await _store.updateRun(
          run.withStatus(
            PipelineStatus.needsInput,
            error: error,
            suggestion: suggestion,
          ),
        );
        _setPause(null);
      case StepDiscarded(:final write):
        await write?.call();
        await _store.deleteRun(run.id);
        _setPause(null);
      case WordFailure(:final error):
        await _recordFailure(handler, run, current, error, pauses: false);
      case QueueFailure(:final error):
        return _recordFailure(handler, run, current, error, pauses: true);
    }
    return true;
  }

  Future<void> _recordSuccess(
    PipelineRun run,
    PipelineStep step,
    StepSucceeded result,
  ) async {
    await result.write?.call();
    await _store.appendSteps(run.id, result.newSteps);
    await _store.updateStep(step.withOutcome(PipelineStatus.done));
    final isFinished = await _firstUnfinishedStep(run.id) == null;
    if (isFinished) {
      await _finish(run);
    } else {
      await _store.updateRun(run.withStatus(PipelineStatus.pending));
    }
    _setPause(null);
  }

  Future<void> _finish(PipelineRun run) async {
    await _store.updateRun(run.withStatus(PipelineStatus.done));
    await _pipelines[run.type]?.onDone?.call(run);
  }

  Future<bool> _recordFailure(
    StepHandler? handler,
    PipelineRun run,
    PipelineStep step,
    StepError error, {
    required bool pauses,
  }) async {
    final policy = handler?.retryPolicyFor(error) ?? const RetryPolicy();
    final attempts = step.attempts + 1;
    final hasAttemptsLeft = attempts < policy.maxAttempts;
    final status = hasAttemptsLeft || pauses
        ? PipelineStatus.pending
        : PipelineStatus.failed;
    final delay = policy.delayAfter(attempts);
    await _store.updateStep(
      step.withOutcome(
        status,
        error: error,
        attempts: attempts,
        nextAttemptAt: delay > Duration.zero ? _now().add(delay) : null,
      ),
    );
    await _store.updateRun(run.withStatus(status, error: error));
    final isPaused = pauses && !hasAttemptsLeft;
    _setPause(isPaused ? error : null);
    return !isPaused;
  }

  void _setPause(StepError? pause) {
    if (_pause == pause || _isDisposed) return;
    _pause = pause;
    _pauseChanges.add(pause);
  }
}
