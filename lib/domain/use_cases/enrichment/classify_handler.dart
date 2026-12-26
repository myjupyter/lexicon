import '../../../data/repositories/word_repository.dart';
import '../../models/language_profile.dart';
import '../../models/pipeline.dart';
import '../../models/retry_policy.dart';
import '../../models/word.dart';
import '../pipeline/step_handler.dart';
import 'classify_parser.dart';
import 'classify_prompt.dart';
import 'enrichment.dart';

class ClassifyHandler implements StepHandler {
  const ClassifyHandler({
    required this._requests,
    required this._words,
    required this._onDuplicate,
  });

  final ModelRequests _requests;
  final WordRepository _words;
  final void Function(String lemma) _onDuplicate;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final prompt = ClassifyPrompt(
      studied: word.studiedLanguage,
      native: word.nativeLanguage,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: word.enteredWord,
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) => switch (ClassifyParser(
        hasNounGender: profileFor(word.studiedLanguage).hasNounGender,
      ).parse(response)) {
        RejectedInput(:final reason, :final suggestion) => StepNeedsInput(
          reason,
          suggestion: suggestion,
        ),
        final ValidWord valid => _accept(word, valid, modelId),
      },
    );
  }

  Future<StepResult> _accept(Word word, ValidWord valid, String modelId) async {
    final variant = valid.variants.first;
    final savedId = await _words.findIdByLemma(
      variant.lemma,
      language: word.studiedLanguage,
      excludingId: word.id,
    );
    if (savedId != null) {
      return StepDiscarded(
        write: () async {
          await _words.delete(word.id);
          _onDuplicate(variant.lemma);
        },
      );
    }
    return StepSucceeded(
      write: () => _words.updateWord(
        word.copyWith(
          lemma: variant.lemma,
          groups: variant.groups,
          modelId: modelId,
        ),
      ),
      newSteps: [
        for (var index = 0; index < variant.groups.length; index++)
          NewStep(groupStep, argument: '$index'),
      ],
    );
  }
}
