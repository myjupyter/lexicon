import '../../models/pipeline.dart';
import 'step_handler.dart';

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
