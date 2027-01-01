import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';

class MarkHandler implements StepHandler {
  const MarkHandler({required this._words, required this._contexts});

  final WordRepository _words;
  final ContextRepository _contexts;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final senses = [
      for (final group in word.groups) ...group.senses ?? const <WordSense>[],
    ];
    if (senses.isEmpty || senses.any((sense) => sense.isLearning)) {
      return const StepSucceeded();
    }
    final met = {
      for (final saved in await _contexts.findByWord(word.id))
        ?saved.link.senseId,
    };
    final metSenses = senses.where((sense) => met.contains(sense.id));
    final marked = metSenses.isEmpty ? [senses.first] : metSenses;
    return StepSucceeded(
      write: () => _words.setLearning(word.id, [
        for (final sense in marked) sense.id,
      ], isLearning: true),
    );
  }
}
