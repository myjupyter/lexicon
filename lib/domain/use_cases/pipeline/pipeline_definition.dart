import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';

class PipelineDefinition {
  const PipelineDefinition({
    required this.type,
    required this.subjectType,
    required this.firstSteps,
    required this.handlers,
    this.onDone,
  });

  final String type;
  final String subjectType;
  final List<NewStep> firstSteps;
  final Map<String, StepHandler> handlers;

  /// Runs once every step of a run is done.
  final Future<void> Function(PipelineRun run)? onDone;
}
