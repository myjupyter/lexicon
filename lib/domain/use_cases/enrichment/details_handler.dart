import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_message.dart';

class DetailsHandler implements StepHandler {
  const DetailsHandler({required this._requests, required this._words});

  final ModelRequests _requests;
  final WordRepository _words;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final index = int.parse(step.argument!);
    final group = word.groups[index];
    final studied = profileFor(word.studiedLanguage);
    final spec = studied.detailsFor(group.partOfSpeech)!;
    final prompt = DetailsPrompt(
      studied: studied,
      native: word.nativeLanguage,
      spec: spec,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: groupMessage(word.headword, group),
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) {
        final details = DetailsParser(
          spec,
          expectsTranslations: prompt.withTranslations,
        ).parse(response);
        return StepSucceeded(
          write: () => _saveDetails(word.id, index, details, modelId),
        );
      },
    );
  }

  Future<void> _saveDetails(
    String wordId,
    int index,
    GroupDetails details,
    String modelId,
  ) async {
    final word = (await _words.findWord(wordId))!;
    final groups = [...word.groups];
    groups[index] = groups[index].withDetails(details);
    await _words.updateWord(word.copyWith(groups: groups, modelId: modelId));
  }
}
