import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/context_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/practice/cards/answer_check.dart';
import '../../../domain/use_cases/practice/cards/card_question.dart';
import '../../../domain/use_cases/practice/cards/hints.dart';
import '../../../domain/use_cases/practice/cards/word_options.dart';
import '../../../domain/use_cases/practice/portion.dart';
import '../../../domain/use_cases/practice/practice.dart';

sealed class CardSessionEvent {
  const CardSessionEvent();
}

final class CardSessionRequested extends CardSessionEvent {
  const CardSessionRequested();
}

final class AnswerChecked extends CardSessionEvent {
  const AnswerChecked(this.input);

  final String input;
}

final class HintRequested extends CardSessionEvent {
  const HintRequested(this.input);

  final String input;
}

final class ChoiceRequested extends CardSessionEvent {
  const ChoiceRequested();
}

final class OptionChosen extends CardSessionEvent {
  const OptionChosen(this.option);

  final String option;
}

final class AnswerRevealed extends CardSessionEvent {
  const AnswerRevealed();
}

final class NextCardRequested extends CardSessionEvent {
  const NextCardRequested();
}

@immutable
sealed class CardSessionState {
  const CardSessionState();

  Object get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other is CardSessionState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class CardSessionLoading extends CardSessionState {
  const CardSessionLoading();
}

final class CardSessionCard extends CardSessionState {
  const CardSessionCard({
    required this.question,
    required this.number,
    required this.total,
    required this.hintsLeft,
    required this.canChoose,
    this.isSecondLook = false,
    this.hint = '',
    this.options,
    this.isWrong = false,
    this.result,
  });

  final CardQuestion question;
  final int number;
  final int total;
  final int hintsLeft;
  final bool canChoose;
  final bool isSecondLook;
  final String hint;
  final List<String>? options;
  final bool isWrong;
  final ReviewResult? result;

  CardSessionCard copyWith({
    int? hintsLeft,
    String? hint,
    List<String>? options,
    bool? isWrong,
    ReviewResult? result,
  }) => CardSessionCard(
    question: question,
    number: number,
    total: total,
    hintsLeft: hintsLeft ?? this.hintsLeft,
    canChoose: canChoose,
    isSecondLook: isSecondLook,
    hint: hint ?? this.hint,
    options: options ?? this.options,
    isWrong: isWrong ?? this.isWrong,
    result: result ?? this.result,
  );

  @override
  Object get _fields => (
    question,
    number,
    total,
    hintsLeft,
    canChoose,
    isSecondLook,
    hint,
    options?.join('\n'),
    isWrong,
    result,
  );
}

final class CardSessionSummary extends CardSessionState {
  const CardSessionSummary({this.full = 0, this.helped = 0, this.failed = 0});

  final int full;
  final int helped;
  final int failed;

  int get total => full + helped + failed;

  @override
  Object get _fields => (full, helped, failed);
}

typedef _Turn = ({String wordId, bool isSecondLook});

class CardSessionBloc extends Bloc<CardSessionEvent, CardSessionState> {
  CardSessionBloc({
    required this._practice,
    required this._words,
    required this._contexts,
    required this.language,
    required this._kind,
    Random? random,
  }) : _random = random ?? Random(),
       super(const CardSessionLoading()) {
    on<CardSessionRequested>(_onRequested);
    on<AnswerChecked>(_onChecked);
    on<HintRequested>(_onHintRequested);
    on<ChoiceRequested>(_onChoiceRequested);
    on<OptionChosen>(_onOptionChosen);
    on<AnswerRevealed>((event, emit) => _score(ReviewResult.revealed, emit));
    on<NextCardRequested>(_onNextRequested);
  }

  static const _exercise = ExerciseType.cards;

  final Practice _practice;
  final WordRepository _words;
  final ContextRepository _contexts;
  final Language language;
  final SessionKind _kind;
  final Random _random;
  final _turns = Queue<_Turn>();
  final _firstScores = <int>[];
  List<Word> _saved = const [];
  int _number = 0;
  int _total = 0;
  bool _isAdvancing = false;

  Future<void> _onRequested(
    CardSessionRequested event,
    Emitter<CardSessionState> emit,
  ) async {
    final ids = await _practice.compose(_exercise, language, _kind);
    _saved = [
      for (final saved
          in await _words.watchNewestFirst(language: language).first)
        saved.word,
    ];
    _turns.addAll([for (final id in ids) (wordId: id, isSecondLook: false)]);
    _total = ids.length;
    await _advance(emit);
  }

  Future<void> _onChecked(
    AnswerChecked event,
    Emitter<CardSessionState> emit,
  ) async {
    final card = _unanswered;
    if (card == null || event.input.trim().isEmpty) return;
    final check = checkAnswer(
      event.input,
      answer: card.question.answer,
      language: language,
    );
    switch (check) {
      case AnswerCheck.wrong:
        emit(card.copyWith(isWrong: true));
      case AnswerCheck.accentOnly:
        await _score(ReviewResult.accent, emit);
      case AnswerCheck.correct:
        await _score(
          card.hint.isEmpty ? ReviewResult.typed : ReviewResult.hinted,
          emit,
        );
    }
  }

  void _onHintRequested(HintRequested event, Emitter<CardSessionState> emit) {
    final card = _unanswered;
    if (card == null || card.hintsLeft == 0) return;
    emit(
      card.copyWith(
        hintsLeft: card.hintsLeft - 1,
        hint: hintedPrefix(
          card.question.answer,
          typed: event.input,
          language: language,
        ),
        isWrong: false,
      ),
    );
  }

  void _onChoiceRequested(
    ChoiceRequested event,
    Emitter<CardSessionState> emit,
  ) {
    final card = _unanswered;
    if (card == null) return;
    emit(card.copyWith(options: _optionsFor(card.question, card.hint)));
  }

  Future<void> _onOptionChosen(
    OptionChosen event,
    Emitter<CardSessionState> emit,
  ) async {
    final card = _unanswered;
    if (card == null) return;
    await _score(
      event.option == card.question.answer
          ? ReviewResult.chosen
          : ReviewResult.wrongChoice,
      emit,
    );
  }

  Future<void> _onNextRequested(
    NextCardRequested event,
    Emitter<CardSessionState> emit,
  ) async {
    final card = state;
    if (_isAdvancing || card is! CardSessionCard || card.result == null) {
      return;
    }
    _isAdvancing = true;
    await _advance(emit);
    _isAdvancing = false;
  }

  CardSessionCard? get _unanswered => switch (state) {
    final CardSessionCard card when card.result == null => card,
    _ => null,
  };

  PracticeMode get _mode => switch (_kind) {
    SessionKind.today => PracticeMode.portion,
    SessionKind.extra => PracticeMode.extra,
    SessionKind.repeat => PracticeMode.repeat,
  };

  List<String>? _optionsFor(CardQuestion question, String revealed) =>
      wordOptions(
        _saved,
        answer: question.answer,
        partOfSpeech: question.partOfSpeech,
        revealed: revealed,
        random: _random,
      );

  Future<void> _score(
    ReviewResult result,
    Emitter<CardSessionState> emit,
  ) async {
    final card = _unanswered;
    if (card == null) return;
    final wordId = card.question.wordId;
    final mode = card.isSecondLook ? PracticeMode.secondLook : _mode;
    if (!card.isSecondLook) _firstScores.add(result.scoreHalves);
    if (needsSecondLook(result, mode)) {
      _turns.add((wordId: wordId, isSecondLook: true));
    }
    emit(card.copyWith(result: result, isWrong: false));
    await _practice.answer(
      wordId,
      exercise: _exercise,
      result: result,
      mode: mode,
    );
  }

  Future<void> _advance(Emitter<CardSessionState> emit) async {
    while (_turns.isNotEmpty) {
      final turn = _turns.removeFirst();
      final word = await _words.findWord(turn.wordId);
      final question = word == null
          ? null
          : cardQuestion(word, [
              for (final met in await _contexts.findByWord(word.id)) met.link,
            ]);
      if (question == null) continue;
      if (!turn.isSecondLook) _number++;
      emit(
        CardSessionCard(
          question: question,
          number: _number,
          total: _total,
          hintsLeft: hintLimit(question.answer),
          canChoose: _optionsFor(question, '') != null,
          isSecondLook: turn.isSecondLook,
        ),
      );
      return;
    }
    int count(int scoreHalves) =>
        _firstScores.where((score) => score == scoreHalves).length;
    emit(
      CardSessionSummary(full: count(2), helped: count(1), failed: count(0)),
    );
  }
}
