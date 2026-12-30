import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';

class PipelineDefinition {
  const PipelineDefinition({
    required this.type,
    required this.subjectType,
    required this.firstSteps,
    required this.handlers,
  });

  final String type;
  final String subjectType;
  final List<NewStep> firstSteps;
  final Map<String, StepHandler> handlers;
}
