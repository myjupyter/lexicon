import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_message.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_parser.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_prompt.dart';

class ConjugateHandler implements StepHandler {
  const ConjugateHandler({required this._requests, required this._words});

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
    final prompt = ConjugationPrompt(studied: profileFor(word.studiedLanguage));
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: groupMessage(word.headword, group),
      responseSchema: prompt.responseSchema,
      onResponse: (response, _) {
        final conjugation = ConjugationParser(prompt.tables).parse(response);
        return StepSucceeded(
          write: () => _saveConjugation(word.id, group.id, conjugation),
        );
      },
    );
  }

  Future<void> _saveConjugation(
    String wordId,
    String groupId,
    ConjugationTables conjugation,
  ) async {
    final word = (await _words.findWord(wordId))!;
    await _words.updateWord(
      word.withGroup(groupId, (group) => group.withConjugation(conjugation)),
    );
  }
}
