import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/domain/use_cases/context/text_links.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';

class ClassifyHandler implements StepHandler {
  const ClassifyHandler({
    required this._requests,
    required this._words,
    required this._contexts,
    required this._links,
    required this._onDuplicate,
  });

  final ModelRequests _requests;
  final WordRepository _words;
  final ContextRepository _contexts;
  final TextLinks _links;
  final void Function(String lemma) _onDuplicate;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final studied = profileFor(word.studiedLanguage);
    final newest = (await _contexts.findByWord(word.id)).firstOrNull;
    final text = newest?.context.text;
    final prompt = ClassifyPrompt(
      studied: studied,
      native: word.nativeLanguage,
      withText: text != null,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: text == null
          ? word.enteredWord
          : '${word.enteredWord}\nText: $text',
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) =>
          switch (ClassifyParser(studied).parse(response)) {
            RejectedInput(:final reason, :final suggestion) => StepNeedsInput(
              reason,
              suggestion: suggestion,
            ),
            final ValidWord valid => _accept(
              word,
              text == null ? valid.withoutTextMarks() : valid,
              modelId,
            ),
          },
    );
  }

  Future<StepResult> _accept(Word word, ValidWord valid, String modelId) async {
    final chosen = valid.chosen;
    final lemmas = {
      for (final variant in chosen == null ? valid.variants : [chosen])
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
            await _links.move(from: word.id, to: savedId);
            await _words.delete(word.id);
            _onDuplicate(lemma);
          },
        );
      }
    }
    if (chosen == null) {
      return StepSucceeded(
        write: () => _words.updateWord(
          word.copyWith(variants: valid.variants, modelId: modelId),
        ),
        newSteps: const [NewStep(chooseStep)],
      );
    }
    final others = <WordVariant>[
      for (final variant in valid.variants)
        if (!identical(variant, chosen)) variant,
    ];
    final groups = expectingDetails(
      word.studiedLanguage,
      others.isEmpty ? chosen.groups : chosen.hintedGroups,
    );
    final matches = await _links.matchStepsFor(word.id);
    return StepSucceeded(
      write: () => _words.updateWord(
        word.copyWith(
          lemma: chosen.lemma,
          groups: groups,
          variants: others,
          modelId: modelId,
        ),
      ),
      newSteps: [
        ...groupSteps(groups),
        ...matches,
        ...detailsSteps(groups),
        const NewStep(markStep),
      ],
    );
  }
}
