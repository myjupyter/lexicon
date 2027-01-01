import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/run_edits.dart';

class TextLinks {
  const TextLinks({
    required this._contexts,
    required this._words,
    required this._pipeline,
  });

  final ContextRepository _contexts;
  final WordRepository _words;
  final PipelineStore _pipeline;

  Future<void> attach(
    String wordId,
    String contextId,
    List<WordSpan> spans,
  ) async {
    final link = await _contexts.link(
      wordId: wordId,
      contextId: contextId,
      spans: spans,
    );
    await _queueMatches(wordId, [link]);
  }

  Future<void> move({required String from, required String to}) async =>
      _queueMatches(to, await _contexts.moveLinks(from: from, to: to));

  Future<List<NewStep>> matchStepsFor(String wordId) async => matchSteps([
    for (final saved in await _contexts.findByWord(wordId)) saved.link,
  ]);

  Future<void> _queueMatches(String wordId, List<ContextLink> links) async {
    if (links.isEmpty) return;
    final word = await _words.findWord(wordId);
    if (word == null || word.groups.isEmpty) return;
    final run = await _pipeline.findRunForSubject(
      Subject(wordSubjectType, wordId),
      enrichPipeline,
    );
    if (run == null) return;
    final waiting = {
      for (final step in await _pipeline.stepsOf(run.id))
        if (step.status != PipelineStatus.done &&
            step.status != PipelineStatus.running)
          NewStep(step.kind, argument: step.argument),
    };
    final added = [
      for (final step in matchSteps(links))
        if (!waiting.contains(step)) step,
    ];
    if (added.isEmpty) return;
    final details = await postponeSteps(_pipeline, run, kind: detailsStep);
    final mark = await postponeSteps(_pipeline, run, kind: markStep);
    await _pipeline.appendSteps(run.id, [...added, ...details, ...mark]);
    if (run.status == PipelineStatus.done ||
        run.status == PipelineStatus.failed) {
      await requeueRun(_pipeline, run);
    }
  }
}
