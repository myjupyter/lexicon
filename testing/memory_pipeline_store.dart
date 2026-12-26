import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/models/run_scope.dart';

class MemoryPipelineStore implements PipelineStore {
  final runs = <String, PipelineRun>{};
  final steps = <String, List<PipelineStep>>{};

  @override
  Future<T> transaction<T>(Future<T> Function() action) => action();

  @override
  Future<void> insertRun(PipelineRun run, List<NewStep> steps) async {
    runs.removeWhere((id, saved) {
      final isReplaced = saved.subject == run.subject && saved.type == run.type;
      if (isReplaced) this.steps.remove(id);
      return isReplaced;
    });
    runs[run.id] = run;
    this.steps[run.id] = [];
    await appendSteps(run.id, steps);
  }

  @override
  Future<PipelineRun?> nextPendingRun({
    Set<String> heldLanes = const {},
    RunScope scope = RunScope.all,
  }) async {
    final pending = runs.values
        .where(
          (run) =>
              run.status == PipelineStatus.pending &&
              !heldLanes.contains(run.lane) &&
              _isIn(run.id, scope),
        )
        .toList();
    pending.sort(
      (a, b) => a.priority == b.priority
          ? a.createdAt.compareTo(b.createdAt)
          : b.priority.compareTo(a.priority),
    );
    return pending.firstOrNull;
  }

  @override
  Future<PipelineRun?> findRun(String runId) async => runs[runId];

  @override
  Future<PipelineRun?> findRunForSubject(Subject subject, String type) async =>
      runs.values
          .where((run) => run.subject == subject && run.type == type)
          .firstOrNull;

  @override
  Future<List<PipelineStep>> stepsOf(String runId) async => [...?steps[runId]];

  @override
  Future<void> updateRun(PipelineRun run) async {
    if (runs.containsKey(run.id)) runs[run.id] = run;
  }

  @override
  Future<void> updateStep(PipelineStep step) async =>
      steps[step.runId]?[step.position] = step;

  @override
  Future<void> appendSteps(String runId, List<NewStep> newSteps) async {
    final saved = steps[runId]!;
    for (final step in newSteps) {
      saved.add(
        PipelineStep(
          runId: runId,
          position: saved.length,
          kind: step.kind,
          argument: step.argument,
        ),
      );
    }
  }

  @override
  Future<void> deleteRun(String runId) async {
    runs.remove(runId);
    steps.remove(runId);
  }

  @override
  Future<void> recoverInterrupted({RunScope scope = RunScope.all}) async {
    for (final run in [...runs.values]) {
      if (run.status == PipelineStatus.running && _isIn(run.id, scope)) {
        runs[run.id] = run.withStatus(PipelineStatus.pending, error: run.error);
      }
    }
    for (final saved in _stepsIn(scope)) {
      for (final step in [...saved]) {
        if (step.status == PipelineStatus.running) {
          saved[step.position] = step.withOutcome(
            PipelineStatus.pending,
            error: step.error,
          );
        }
      }
    }
  }

  @override
  Future<void> resetAttempts({RunScope scope = RunScope.all}) async {
    for (final saved in _stepsIn(scope)) {
      for (final step in [...saved]) {
        if (step.status == PipelineStatus.pending ||
            step.status == PipelineStatus.running) {
          saved[step.position] = step.withOutcome(
            step.status,
            error: step.error,
            attempts: 0,
          );
        }
      }
    }
  }

  bool _isIn(String runId, RunScope scope) => scope.includes(runs[runId]!.type);

  Iterable<List<PipelineStep>> _stepsIn(RunScope scope) => [
    for (final MapEntry(:key, :value) in steps.entries)
      if (_isIn(key, scope)) value,
  ];
}
