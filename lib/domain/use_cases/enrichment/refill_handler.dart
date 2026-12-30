import '../../../data/repositories/context_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../utils/lookup_key.dart';
import '../../models/language_profile.dart';
import '../../models/pipeline.dart';
import '../../models/retry_policy.dart';
import '../../models/word.dart';
import '../../models/word_group.dart';
import '../context/text_links.dart';
import '../pipeline/step_handler.dart';
import 'classify_parser.dart';
import 'classify_prompt.dart';
import 'enrichment.dart';

class RefillHandler implements StepHandler {
  const RefillHandler({
    required this._requests,
    required this._words,
    required this._contexts,
    required this._links,
  });

  final ModelRequests _requests;
  final WordRepository _words;
  final ContextRepository _contexts;
  final TextLinks _links;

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
      withText: false,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: word.headword,
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) async {
        final groups = expectingDetails(
          word.studiedLanguage,
          _freshGroups(word, ClassifyParser(studied).parse(response)),
        );
        final matches = await _links.matchStepsFor(word.id);
        return StepSucceeded(
          write: () => _replaceContent(word.id, groups, modelId),
          newSteps: [
            ...groupSteps(groups),
            ...matches,
            ...detailsSteps(groups),
          ],
        );
      },
    );
  }

  List<WordGroup> _freshGroups(Word word, Classification classification) {
    final isNarrowedToOneMeaning = word.groups.any(
      (group) => group.hint != null,
    );
    if (classification case ValidWord(:final variants)
        when !isNarrowedToOneMeaning) {
      final sameWord = [
        for (final variant in variants)
          if (lookupKey(variant.lemma) == lookupKey(word.headword)) variant,
      ];
      if (sameWord.length == 1) return sameWord.single.groups;
      if (sameWord.length > 1) {
        return [for (final variant in sameWord) ...variant.hintedGroups];
      }
    }
    return [for (final group in word.groups) group.withoutContent()];
  }

  Future<void> _replaceContent(
    String wordId,
    List<WordGroup> groups,
    String modelId,
  ) async {
    final word = (await _words.findWord(wordId))!;
    await _words.updateWord(word.copyWith(groups: groups, modelId: modelId));
    for (final saved in await _contexts.findByWord(wordId)) {
      await _contexts.saveMatch(saved.link.id);
    }
  }
}
