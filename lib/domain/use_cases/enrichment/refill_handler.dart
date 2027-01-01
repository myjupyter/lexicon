import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/domain/use_cases/context/text_links.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';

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
            const NewStep(markStep),
          ],
        );
      },
    );
  }

  List<WordGroup> _freshGroups(Word word, Classification classification) {
    final sameWord = [
      if (classification case ValidWord(:final variants))
        for (final variant in variants)
          if (lookupKey(variant.lemma) == lookupKey(word.headword)) variant,
    ];
    final isNarrowedToOneMeaning = word.groups.any(
      (group) => group.hint != null,
    );
    final groups = switch (sameWord) {
      [] => [for (final group in word.groups) group.withoutContent()],
      _ when isNarrowedToOneMeaning => [
        for (final group in word.groups) _corrected(group, word, sameWord),
      ],
      [final only] => only.groups,
      _ => [for (final variant in sameWord) ...variant.hintedGroups],
    };
    return _keepingContent(groups, word.groups);
  }

  WordGroup _corrected(WordGroup old, Word word, List<WordVariant> sameWord) {
    final fresh = [
      for (final variant in sameWord)
        for (final group in variant.groups)
          if (group.partOfSpeech == old.partOfSpeech) group,
    ];
    final isOnlyOne =
        word.groups
            .where((group) => group.partOfSpeech == old.partOfSpeech)
            .length ==
        1;
    if (fresh.length != 1 || !isOnlyOne) return old.withoutContent();
    return switch (old.hint) {
      final hint? => fresh.single.withHint(hint),
      null => fresh.single,
    };
  }

  List<WordGroup> _keepingContent(
    List<WordGroup> groups,
    List<WordGroup> previous,
  ) {
    final unused = [...previous];
    final matches = List<WordGroup?>.filled(groups.length, null);
    void match(bool Function(WordGroup group, WordGroup old) isSame) {
      for (final (index, group) in groups.indexed) {
        if (matches[index] != null) continue;
        final found = unused.indexWhere((old) => isSame(group, old));
        if (found >= 0) matches[index] = unused.removeAt(found);
      }
    }

    match(
      (group, old) =>
          group.partOfSpeech == old.partOfSpeech &&
          group.transcription == old.transcription,
    );
    match((group, old) => group.partOfSpeech == old.partOfSpeech);
    return [
      for (final (index, group) in groups.indexed)
        switch (matches[index]) {
          final old? => group.withContentOf(old),
          null => group,
        },
    ];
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
