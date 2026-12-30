import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../models/word.dart';
import '../enrichment/enrichment.dart';
import '../pipeline/pipeline_definition.dart';
import 'conjugate_handler.dart';

const conjugateStep = 'conjugate';

PipelineDefinition conjugationPipeline({
  required SettingsRepository settings,
  required WordRepository words,
}) => PipelineDefinition(
  type: conjugatePipeline,
  subjectType: wordSubjectType,
  firstSteps: const [],
  handlers: {
    conjugateStep: ConjugateHandler(
      requests: ModelRequests(settings: settings),
      words: words,
    ),
  },
);
