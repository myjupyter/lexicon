import 'dart:convert';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/word.dart';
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
    this.attempt = 1,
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
      attempt: json['attempt'] as int,
    );
  }

  final GapAction action;
  final PracticeMode mode;
  final String senseId;
  final String answer;
  final String text;
  final bool isTranslated;
  final int attempt;

  String encode() => jsonEncode({
    'action': action.name,
    'mode': mode.name,
    'senseId': senseId,
    'answer': answer,
    'text': text,
    'translated': isTranslated,
    'attempt': attempt,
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
    if (_isWrongForm(input, word)) {
      return const StepSucceeded(newSteps: [NewStep(changeFormStep)]);
    }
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

  bool _isWrongForm(GapInput input, Word word) {
    bool matches(String form) =>
        checkAnswer(input.text, answer: form, language: word.studiedLanguage) ==
        AnswerCheck.correct;

    if (input.action != GapAction.typed) return false;
    final isAccepted =
        checkAnswer(
          input.text,
          answer: input.answer,
          language: word.studiedLanguage,
        ) !=
        AnswerCheck.wrong;
    return !isAccepted &&
        [
          word.headword,
          for (final group in word.groups) ...[
            ...?group.details?.forms.values.map((form) => form.text),
            ...?group.conjugation?.values.expand(
              (cells) => cells.map((cell) => cell.text),
            ),
          ],
        ].any((form) => form.isNotEmpty && matches(form));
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
          AnswerCheck.wrong =>
            input.attempt < typedAttempts ? null : ReviewResult.missed,
          AnswerCheck.accentOnly => ReviewResult.accent,
          AnswerCheck.correct =>
            input.isTranslated || input.attempt > 1
                ? ReviewResult.hinted
                : ReviewResult.typed,
        };
    }
  }
}
