import '../../../data/repositories/context_repository.dart';
import '../../models/pipeline.dart';
import '../../models/source_context.dart';
import '../pipeline/pipeline_definition.dart';
import 'text_translator.dart';
import 'translate_handler.dart';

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
