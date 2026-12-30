import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/context/translate_handler.dart';

const translateStep = 'translate';

PipelineDefinition translationPipeline({
  required TextTranslator translator,
  required ContextRepository contexts,
}) => PipelineDefinition(
  type: translatePipeline,
  subjectType: contextSubjectType,
  firstSteps: const [NewStep(translateStep)],
  handlers: {
    translateStep: TranslateHandler(translator: translator, contexts: contexts),
  },
);
