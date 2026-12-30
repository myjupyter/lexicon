import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';

Future<void> requeueRun(PipelineStore store, PipelineRun run) async {
  for (final step in await store.stepsOf(run.id)) {
    if (step.status != PipelineStatus.done) {
      await store.updateStep(
        step.withOutcome(PipelineStatus.pending, attempts: 0),
      );
    }
  }
  await store.updateRun(run.withStatus(PipelineStatus.pending));
}

Future<List<NewStep>> postponeSteps(
  PipelineStore store,
  PipelineRun run, {
  required String kind,
}) async {
  final postponed = <NewStep>[];
  for (final step in await store.stepsOf(run.id)) {
    if (step.kind == kind &&
        step.status != PipelineStatus.done &&
        step.status != PipelineStatus.running) {
      await store.updateStep(step.withOutcome(PipelineStatus.done));
      postponed.add(NewStep(kind, argument: step.argument));
    }
  }
  return postponed;
}
