import '../../../data/repositories/word_repository.dart';
import '../../models/language_profile.dart';
import '../../models/pipeline.dart';
import '../../models/retry_policy.dart';
import '../../models/word.dart';
import '../../../utils/lookup_key.dart';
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
    final studied = profileFor(word.studiedLanguage);
    final prompt = ClassifyPrompt(
      studied: studied,
      native: word.nativeLanguage,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: word.enteredWord,
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) =>
          switch (ClassifyParser(studied).parse(response)) {
            RejectedInput(:final reason, :final suggestion) => StepNeedsInput(
              reason,
              suggestion: suggestion,
            ),
            final ValidWord valid => _accept(word, valid, modelId),
          },
    );
  }

  Future<StepResult> _accept(Word word, ValidWord valid, String modelId) async {
    final lemmas = {
      for (final variant in valid.variants)
        lookupKey(variant.lemma): variant.lemma,
    };
    if (lemmas.length == 1) {
      final lemma = lemmas.values.single;
      final savedId = await _words.findIdByLemma(
        lemma,
        language: word.studiedLanguage,
        excludingId: word.id,
      );
      if (savedId != null) {
        return StepDiscarded(
          write: () async {
            await _words.delete(word.id);
            _onDuplicate(lemma);
          },
        );
      }
    }
    if (valid.variants.length > 1) {
      return StepSucceeded(
        write: () => _words.updateWord(
          word.copyWith(variants: valid.variants, modelId: modelId),
        ),
        newSteps: const [NewStep(chooseStep)],
      );
    }
    final variant = valid.variants.single;
    final groups = expectingDetails(word.studiedLanguage, variant.groups);
    return StepSucceeded(
      write: () => _words.updateWord(
        word.copyWith(lemma: variant.lemma, groups: groups, modelId: modelId),
      ),
      newSteps: [...groupSteps(groups), ...detailsSteps(groups)],
    );
  }
}
