import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugate_handler.dart';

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
