import 'dart:convert';

import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

const answerStep = 'answer';
const checkStep = 'check';
const scoreStep = 'score';

String reviewType(ExerciseType exercise) => 'review_${exercise.name}';

final reviewTypes = {
  for (final exercise in ExerciseType.values) reviewType(exercise),
};

PipelineDefinition reviewPipeline({
  required ExerciseType exercise,
  required StepHandler check,
  required Practice practice,
}) => PipelineDefinition(
  type: reviewType(exercise),
  subjectType: wordSubjectType,
  firstSteps: const [NewStep(answerStep)],
  handlers: {
    answerStep: const AnswerHandler(),
    checkStep: check,
    scoreStep: ScoreHandler(exercise: exercise, practice: practice),
  },
);

String scoreArgument(ReviewResult result, PracticeMode mode) =>
    jsonEncode({'result': result.name, 'mode': mode.name});

({ReviewResult result, PracticeMode mode}) readScore(String argument) {
  final json = jsonDecode(argument) as Map<String, dynamic>;
  return (
    result: ReviewResult.values.byName(json['result'] as String),
    mode: PracticeMode.values.byName(json['mode'] as String),
  );
}

class AnswerHandler implements StepHandler {
  const AnswerHandler();

  @override
  RetryPolicy retryPolicyFor(StepError error) => const RetryPolicy();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final input = step.argument;
    return input == null
        ? const StepNeedsInput(StepError.awaitingAnswer)
        : StepSucceeded(newSteps: [NewStep(checkStep, argument: input)]);
  }
}

class ScoreHandler implements StepHandler {
  const ScoreHandler({required this._exercise, required this._practice});

  final ExerciseType _exercise;
  final Practice _practice;

  @override
  RetryPolicy retryPolicyFor(StepError error) => const RetryPolicy();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final (:result, :mode) = readScore(step.argument!);
    return StepSucceeded(
      write: () => _practice.answer(
        run.subject.id,
        exercise: _exercise,
        result: result,
        mode: mode,
      ),
    );
  }
}
