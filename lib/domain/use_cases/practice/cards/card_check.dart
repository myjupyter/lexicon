import 'dart:convert';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/answer_check.dart';

enum CardAction { typed, chosen, revealed }

class CardInput {
  const CardInput(
    this.action, {
    required this.mode,
    required this.senseId,
    this.text = '',
    this.isHinted = false,
    this.attempt = 1,
  });

  factory CardInput.decode(String argument) {
    final json = jsonDecode(argument) as Map<String, dynamic>;
    return CardInput(
      CardAction.values.byName(json['action'] as String),
      mode: PracticeMode.values.byName(json['mode'] as String),
      senseId: json['senseId'] as String,
      text: json['text'] as String,
      isHinted: json['hinted'] as bool,
      attempt: json['attempt'] as int,
    );
  }

  final CardAction action;
  final PracticeMode mode;
  final String senseId;
  final String text;
  final bool isHinted;
  final int attempt;

  String encode() => jsonEncode({
    'action': action.name,
    'mode': mode.name,
    'senseId': senseId,
    'text': text,
    'hinted': isHinted,
    'attempt': attempt,
  });
}

class CardCheckHandler implements StepHandler {
  const CardCheckHandler(this._words);

  final WordRepository _words;

  @override
  RetryPolicy retryPolicyFor(StepError error) => const RetryPolicy();

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final input = CardInput.decode(step.argument!);
    final result = _resultOf(input, word);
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

  ReviewResult? _resultOf(CardInput input, Word word) {
    switch (input.action) {
      case CardAction.revealed:
        return ReviewResult.revealed;
      case CardAction.chosen:
        return input.text == word.headword
            ? ReviewResult.chosen
            : ReviewResult.wrongChoice;
      case CardAction.typed:
        return switch (checkAnswer(
          input.text,
          answer: word.headword,
          language: word.studiedLanguage,
        )) {
          AnswerCheck.wrong =>
            input.attempt < typedAttempts ? null : ReviewResult.missed,
          AnswerCheck.accentOnly => ReviewResult.accent,
          AnswerCheck.correct =>
            input.isHinted || input.attempt > 1
                ? ReviewResult.hinted
                : ReviewResult.typed,
        };
    }
  }
}
