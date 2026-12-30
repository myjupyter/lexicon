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
    final index = int.parse(step.argument!);
    final prompt = GroupPrompt(
      studied: word.studiedLanguage,
      native: word.nativeLanguage,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: groupMessage(word.headword, word.groups[index]),
      responseSchema: prompt.responseSchema,
      onResponse: (response, modelId) {
        final senses = GroupParser(expectsTranslations: prompt.withTranslations)
            .parse(response);
        return StepSucceeded(
          write: () => _saveSenses(word.id, index, senses, modelId),
        );
      },
    );
  }

  Future<void> _saveSenses(
    String wordId,
    int index,
    List<WordSense> senses,
    String modelId,
  ) async {
    final word = (await _words.findWord(wordId))!;
    final groups = [...word.groups];
    groups[index] = groups[index].withSenses(senses);
    await _words.updateWord(word.copyWith(groups: groups, modelId: modelId));
  }
}
