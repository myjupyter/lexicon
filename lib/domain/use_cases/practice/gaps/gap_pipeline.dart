import 'dart:convert';
import 'dart:math';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/practice/sense_selection.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_parser.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_prompt.dart';

const prepareGapsPipeline = 'prepare_gaps';
const practiceSubjectType = 'practice';
const generateStep = 'generate';
const readyStep = 'ready';
const gapBatchSize = 10;

List<NewStep> generateSteps(List<AskedWord> asked, LanguageLevel level) => [
  for (var from = 0; from < asked.length; from += gapBatchSize)
    NewStep(
      generateStep,
      argument: jsonEncode({
        'words': [
          for (final (:wordId, :senseId) in asked.sublist(
            from,
            min(from + gapBatchSize, asked.length),
          ))
            {'wordId': wordId, 'senseId': senseId},
        ],
        'level': level.name,
      }),
    ),
];

List<GapTask> readyTasks(List<PipelineStep> steps) => [
  for (final step in steps)
    if (step.kind == readyStep)
      for (final task in jsonDecode(step.argument!) as List)
        GapTask.fromJson(task as Map<String, dynamic>),
];

RetryPolicy gapRetryPolicy(StepError error) => switch (error) {
  StepError.invalidOutput ||
  StepError.serverError => const RetryPolicy(maxAttempts: 2),
  _ => const RetryPolicy(),
};

PipelineDefinition gapPipeline({
  required ModelRequests requests,
  required WordRepository words,
}) => PipelineDefinition(
  type: prepareGapsPipeline,
  subjectType: practiceSubjectType,
  firstSteps: const [],
  handlers: {
    generateStep: GenerateGapsHandler(requests: requests, words: words),
    readyStep: const ReadyGapsHandler(),
  },
);

class GenerateGapsHandler implements StepHandler {
  const GenerateGapsHandler({required this._requests, required this._words});

  final ModelRequests _requests;
  final WordRepository _words;

  @override
  RetryPolicy retryPolicyFor(StepError error) => gapRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final argument = jsonDecode(step.argument!) as Map<String, dynamic>;
    final words = await _find([
      for (final each in argument['words'] as List)
        (
          wordId: (each as Map)['wordId'] as String,
          senseId: each['senseId'] as String,
        ),
    ]);
    if (words.isEmpty) return _ready(const []);
    final prompt = GapPrompt(
      studied: Language.fromCode(run.subject.id),
      level: LanguageLevel.values.byName(argument['level'] as String),
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: prompt.userMessage(words),
      responseSchema: prompt.responseSchema,
      onResponse: (response, _) => _ready(
        parseGapTasks(
          response,
          asked: [
            for (final (:word, :used) in words)
              (wordId: word.id, senseId: used.sense.id),
          ],
        ),
      ),
    );
  }

  Future<List<GapWord>> _find(List<AskedWord> asked) async {
    final found = <GapWord>[];
    for (final (:wordId, :senseId) in asked) {
      final word = await _words.findWord(wordId);
      if (word == null) continue;
      final used = senseById(word, senseId);
      if (used != null) found.add((word: word, used: used));
    }
    return found;
  }

  StepSucceeded _ready(List<GapTask> tasks) => StepSucceeded(
    newSteps: [
      NewStep(
        readyStep,
        argument: jsonEncode([for (final task in tasks) task.toJson()]),
      ),
    ],
  );
}

class ReadyGapsHandler implements StepHandler {
  const ReadyGapsHandler();

  @override
  RetryPolicy retryPolicyFor(StepError error) => const RetryPolicy();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async =>
      const StepSucceeded();
}
