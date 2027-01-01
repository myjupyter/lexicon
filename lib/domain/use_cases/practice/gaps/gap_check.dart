import 'dart:convert';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/practice/answer_check.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';

enum GapAction { typed, chosen, revealed }

class GapInput {
  const GapInput(
    this.action, {
    required this.mode,
    required this.senseId,
    required this.answer,
    this.text = '',
    this.isTranslated = false,
  });

  factory GapInput.decode(String argument) {
    final json = jsonDecode(argument) as Map<String, dynamic>;
    return GapInput(
      GapAction.values.byName(json['action'] as String),
      mode: PracticeMode.values.byName(json['mode'] as String),
      senseId: json['senseId'] as String,
      answer: json['answer'] as String,
      text: json['text'] as String,
      isTranslated: json['translated'] as bool,
    );
  }

  final GapAction action;
  final PracticeMode mode;
  final String senseId;
  final String answer;
  final String text;
  final bool isTranslated;

  String encode() => jsonEncode({
    'action': action.name,
    'mode': mode.name,
    'senseId': senseId,
    'answer': answer,
    'text': text,
    'translated': isTranslated,
  });
}

class GapCheckHandler implements StepHandler {
  const GapCheckHandler(this._words);

  final WordRepository _words;

  @override
  RetryPolicy retryPolicyFor(StepError error) => const RetryPolicy();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final input = GapInput.decode(step.argument!);
    final result = _resultOf(input, word.studiedLanguage);
    return StepSucceeded(
      newSteps: [
        if (result == null)
          const NewStep(answerStep)
        else
          NewStep(
            scoreStep,
            argument: scoreArgument(result, input.mode, senseId: input.senseId),
          ),
      ],
    );
  }

  ReviewResult? _resultOf(GapInput input, Language language) {
    switch (input.action) {
      case GapAction.revealed:
        return ReviewResult.revealed;
      case GapAction.chosen:
        return input.text == input.answer
            ? ReviewResult.chosen
            : ReviewResult.wrongChoice;
      case GapAction.typed:
        return switch (checkAnswer(
          input.text,
          answer: input.answer,
          language: language,
        )) {
          AnswerCheck.wrong => null,
          AnswerCheck.accentOnly => ReviewResult.accent,
          AnswerCheck.correct =>
            input.isTranslated ? ReviewResult.hinted : ReviewResult.typed,
        };
    }
  }
}
