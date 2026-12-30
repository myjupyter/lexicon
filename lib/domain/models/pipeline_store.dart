import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/run_scope.dart';

abstract interface class PipelineStore {
  Future<T> transaction<T>(Future<T> Function() action);
  Future<void> insertRun(PipelineRun run, List<NewStep> steps);
  Future<PipelineRun?> nextPendingRun({
    Set<String> heldLanes = const {},
    RunScope scope = RunScope.all,
  });
  Future<PipelineRun?> findRun(String runId);
  Future<PipelineRun?> findRunForSubject(Subject subject, String type);
  Future<List<PipelineStep>> stepsOf(String runId);
  Future<void> updateRun(PipelineRun run);
  Future<void> updateStep(PipelineStep step);
  Future<void> appendSteps(String runId, List<NewStep> steps);
  Future<void> deleteRun(String runId);
  Future<void> recoverInterrupted({RunScope scope = RunScope.all});
  Future<void> resetAttempts({RunScope scope = RunScope.all});
}
