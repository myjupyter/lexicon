import 'package:drift/drift.dart';

import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/data/repositories/run_rows.dart';

class PipelineRepository implements PipelineStore {
  const PipelineRepository(this._database);

  final AppDatabase _database;

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _database.transaction(action);

  @override
  Future<void> insertRun(PipelineRun run, List<NewStep> steps) =>
      transaction(() async {
        await (_database.delete(
          _database.pipelineRuns,
        )..where((runs) => _targets(runs, run.subject, run.type))).go();
        await _database.into(_database.pipelineRuns).insert(toRunRow(run));
        await appendSteps(run.id, steps);
      });

  @override
  Future<PipelineRun?> nextPendingRun({
    Set<String> heldLanes = const {},
    RunScope scope = RunScope.all,
  }) async {
    final query = _database.select(_database.pipelineRuns)
      ..where(
        (runs) =>
            runs.status.equals(PipelineStatus.pending.name) &
            (runs.lane.isNull() | runs.lane.isNotIn(heldLanes)),
      )
      ..orderBy([
        (runs) => OrderingTerm.desc(runs.priority),
        (runs) => OrderingTerm.asc(runs.createdAt),
        (runs) => OrderingTerm.asc(runs.rowId),
      ])
      ..limit(1);
    query.where((runs) => _isIn(runs, scope));
    final row = await query.getSingleOrNull();
    return row == null ? null : toRun(row);
  }

  @override
  Future<PipelineRun?> findRun(String runId) async {
    final query = _database.select(_database.pipelineRuns)
      ..where((runs) => runs.id.equals(runId));
    final row = await query.getSingleOrNull();
    return row == null ? null : toRun(row);
  }

  @override
  Future<PipelineRun?> findRunForSubject(Subject subject, String type) async {
    final query = _database.select(_database.pipelineRuns)
      ..where((runs) => _targets(runs, subject, type));
    final row = await query.getSingleOrNull();
    return row == null ? null : toRun(row);
  }

  @override
  Future<List<PipelineStep>> stepsOf(String runId) async {
    final query = _database.select(_database.pipelineSteps)
      ..where((steps) => steps.runId.equals(runId))
      ..orderBy([(steps) => OrderingTerm.asc(steps.position)]);
    return [for (final row in await query.get()) _toStep(row)];
  }

  @override
  Future<void> updateRun(PipelineRun run) =>
      _database.update(_database.pipelineRuns).replace(toRunRow(run));

  @override
  Future<void> updateStep(PipelineStep step) =>
      _database.update(_database.pipelineSteps).replace(_toStepRow(step));

  @override
  Future<void> appendSteps(String runId, List<NewStep> steps) async {
    final first = (await stepsOf(runId)).length;
    for (final (index, step) in steps.indexed) {
      await _database
          .into(_database.pipelineSteps)
          .insert(
            _toStepRow(
              PipelineStep(
                runId: runId,
                position: first + index,
                kind: step.kind,
                argument: step.argument,
              ),
            ),
          );
    }
  }

  @override
  Future<void> deleteRun(String runId) => (_database.delete(
    _database.pipelineRuns,
  )..where((runs) => runs.id.equals(runId))).go();

  @override
  Future<void> recoverInterrupted({RunScope scope = RunScope.all}) =>
      transaction(() async {
        final running = PipelineStatus.running.name;
        final pending = Value(PipelineStatus.pending.name);
        await (_database.update(_database.pipelineSteps)..where(
              (steps) => steps.status.equals(running) & _isStepIn(steps, scope),
            ))
            .write(PipelineStepsCompanion(status: pending));
        await (_database.update(_database.pipelineRuns)..where(
              (runs) => runs.status.equals(running) & _isIn(runs, scope),
            ))
            .write(PipelineRunsCompanion(status: pending));
      });

  @override
  Future<void> resetAttempts({RunScope scope = RunScope.all}) =>
      (_database.update(_database.pipelineSteps)..where(
            (steps) =>
                steps.status.isIn([
                  PipelineStatus.pending.name,
                  PipelineStatus.running.name,
                ]) &
                _isStepIn(steps, scope),
          ))
          .write(
            const PipelineStepsCompanion(
              attempts: Value(0),
              nextAttemptAt: Value(null),
            ),
          );

  Expression<bool> _isIn($PipelineRunsTable runs, RunScope scope) =>
      scope.isExclusion
      ? runs.type.isNotIn(scope.types)
      : runs.type.isIn(scope.types);

  Expression<bool> _isStepIn($PipelineStepsTable steps, RunScope scope) {
    final runs = _database.pipelineRuns;
    return steps.runId.isInQuery(
      _database.selectOnly(runs)
        ..addColumns([runs.id])
        ..where(_isIn(runs, scope)),
    );
  }

  Expression<bool> _targets(
    $PipelineRunsTable runs,
    Subject subject,
    String type,
  ) =>
      runs.subjectType.equals(subject.type) &
      runs.subjectId.equals(subject.id) &
      runs.type.equals(type);

  PipelineStep _toStep(StepRow row) => PipelineStep(
    runId: row.runId,
    position: row.position,
    kind: row.kind,
    argument: row.argument,
    status: PipelineStatus.values.byName(row.status),
    error: toStepError(row.errorCode),
    attempts: row.attempts,
    nextAttemptAt: switch (row.nextAttemptAt) {
      final millis? => DateTime.fromMillisecondsSinceEpoch(millis),
      null => null,
    },
  );

  StepRow _toStepRow(PipelineStep step) => StepRow(
    runId: step.runId,
    position: step.position,
    kind: step.kind,
    argument: step.argument,
    status: step.status.name,
    errorCode: step.error?.name,
    attempts: step.attempts,
    nextAttemptAt: step.nextAttemptAt?.millisecondsSinceEpoch,
  );
}
