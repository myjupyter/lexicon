import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';

class TranslateHandler implements StepHandler {
  const TranslateHandler({required this._translator, required this._contexts});

  final TextTranslator _translator;
  final ContextRepository _contexts;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final context = await _contexts.find(run.subject.id);
    if (context == null) return const StepDiscarded();
    if (!context.awaitsTranslation) return const StepSucceeded();
    return _translator.request(
      context.text,
      studied: context.studiedLanguage,
      native: context.nativeLanguage,
      onTranslation: (translation) => StepSucceeded(
        write: () => _contexts.saveTranslation(context.id, translation),
      ),
    );
  }
}
