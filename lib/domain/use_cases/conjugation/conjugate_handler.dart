import '../../../data/repositories/word_repository.dart';
import '../../models/conjugation.dart';
import '../../models/language_profile.dart';
import '../../models/pipeline.dart';
import '../../models/retry_policy.dart';
import '../enrichment/enrichment.dart';
import '../enrichment/group_message.dart';
import '../pipeline/step_handler.dart';
import 'conjugation_parser.dart';
import 'conjugation_prompt.dart';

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
    final index = int.parse(step.argument!);
    final tables = profileFor(word.studiedLanguage)
        .conjugation!
        .requestedTables;
    final prompt = ConjugationPrompt(
      studied: word.studiedLanguage,
      tables: tables,
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: groupMessage(word.headword, word.groups[index]),
      responseSchema: prompt.responseSchema,
      onResponse: (response, _) {
        final conjugation = ConjugationParser(tables).parse(response);
        return StepSucceeded(
          write: () => _saveConjugation(word.id, index, conjugation),
        );
      },
    );
  }

  Future<void> _saveConjugation(
    String wordId,
    int index,
    ConjugationTables conjugation,
  ) async {
    final word = (await _words.findWord(wordId))!;
    final groups = [...word.groups];
    groups[index] = groups[index].withConjugation(conjugation);
    await _words.updateWord(word.copyWith(groups: groups));
  }
}
