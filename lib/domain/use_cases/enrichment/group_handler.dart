import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_message.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_prompt.dart';

class GroupHandler implements StepHandler {
  const GroupHandler({required this._requests, required this._words});

  final ModelRequests _requests;
  final WordRepository _words;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final group = word.groupById(step.argument!);
    if (group == null) return const StepSucceeded();
    final prompt = GroupPrompt(
      studied: word.studiedLanguage,
      native: word.nativeLanguage,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: groupMessage(word.headword, group),
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) {
        final senses = GroupParser(expectsTranslations: prompt.withTranslations)
            .parse(response);
        return StepSucceeded(
          write: () => _saveSenses(word.id, group.id, senses, modelId),
        );
      },
    );
  }

  Future<void> _saveSenses(
    String wordId,
    String groupId,
    List<WordSense> senses,
    String modelId,
  ) async {
    final word = (await _words.findWord(wordId))!;
    await _words.updateWord(
      word
          .withGroup(groupId, (group) => group.withSenses(senses))
          .copyWith(modelId: modelId),
    );
  }
}
