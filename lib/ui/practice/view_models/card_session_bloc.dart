import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_check.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_question.dart';
import 'package:lexicon/domain/use_cases/practice/cards/hints.dart';
import 'package:lexicon/domain/use_cases/practice/cards/word_options.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice_session.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/ui/practice/view_models/session_results.dart';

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
    this.isScoredToday = false,
    this.hint = '',
    this.options,
    this.isWrong = false,
    this.isFailed = false,
    this.attemptsLeft = typedAttempts,
    this.result,
  });

  final CardQuestion question;
  final int number;
  final int total;
  final int hintsLeft;
  final bool canChoose;
  final bool isSecondLook;
  final bool isScoredToday;
  final String hint;
  final List<String>? options;
  final bool isWrong;
  final bool isFailed;
  final int attemptsLeft;
  final ReviewResult? result;

  CardSessionCard copyWith({
    int? hintsLeft,
    String? hint,
    List<String>? options,
    bool? isWrong,
    bool? isFailed,
    int? attemptsLeft,
    ReviewResult? result,
  }) => CardSessionCard(
    question: question,
    number: number,
    total: total,
    hintsLeft: hintsLeft ?? this.hintsLeft,
    canChoose: canChoose,
    isSecondLook: isSecondLook,
    isScoredToday: isScoredToday,
    hint: hint ?? this.hint,
    options: options ?? this.options,
    isWrong: isWrong ?? this.isWrong,
    isFailed: isFailed ?? this.isFailed,
    attemptsLeft: attemptsLeft ?? this.attemptsLeft,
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
    isScoredToday,
    hint,
    options?.join('\n'),
    isWrong,
    isFailed,
    attemptsLeft,
    result,
  );
}

final class CardSessionSummary extends CardSessionState
    implements SessionResults {
  const CardSessionSummary({
    this.full = const [],
    this.helped = const [],
    this.failed = const [],
  });

  @override
  final List<SummaryWord> full;
  @override
  final List<SummaryWord> helped;
  @override
  final List<SummaryWord> failed;

  int get total => full.length + helped.length + failed.length;

  @override
  Object get _fields => [full, helped, failed].map((words) => '$words').join();
}

class CardSessionBloc extends Bloc<CardSessionEvent, CardSessionState> {
  CardSessionBloc({
    required this._practice,
    required this._reviews,
    required this._words,
    required this.language,
    required this._kind,
    Random? random,
  }) : _random = random ?? Random(),
       super(const CardSessionLoading()) {
    on<CardSessionRequested>(_onRequested);
    on<AnswerChecked>(_onChecked);
    on<HintRequested>(_onHintRequested);
    on<ChoiceRequested>(_onChoiceRequested);
    on<OptionChosen>(
      (event, emit) => _submit(CardAction.chosen, emit, text: event.option),
    );
    on<AnswerRevealed>((event, emit) => _submit(CardAction.revealed, emit));
    on<NextCardRequested>(_onNextRequested);
  }

  static const _exercise = ExerciseType.cards;

  final Practice _practice;
  final Reviews _reviews;
  final WordRepository _words;
  final Language language;
  final SessionKind _kind;
  final Random _random;
  late final PracticeSession _session;
  late SessionTurn _turn;
  late String _runId;
  List<Word> _saved = const [];
  final _headwords = <String, String>{};
  bool _isBusy = false;

  Future<void> _onRequested(
    CardSessionRequested event,
    Emitter<CardSessionState> emit,
  ) async {
    final ids = await _practice.compose(_exercise, language, _kind);
    _saved = await _words.findByLanguage(language);
    _session = PracticeSession(ids, kind: _kind);
    await _advance(emit);
  }

  Future<void> _onChecked(
    AnswerChecked event,
    Emitter<CardSessionState> emit,
  ) async {
    if (event.input.trim().isEmpty) return;
    await _submit(CardAction.typed, emit, text: event.input);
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

  Future<void> _onNextRequested(
    NextCardRequested event,
    Emitter<CardSessionState> emit,
  ) async {
    final card = state;
    if (_isBusy || card is! CardSessionCard || card.result == null) return;
    _isBusy = true;
    await _advance(emit);
    _isBusy = false;
  }

  CardSessionCard? get _unanswered => switch (state) {
    final CardSessionCard card when card.result == null => card,
    _ => null,
  };

  List<String>? _optionsFor(CardQuestion question, String revealed) =>
      wordOptions(
        _saved,
        answer: question.answer,
        partOfSpeech: question.partOfSpeech,
        revealed: revealed,
        random: _random,
      );

  Future<void> _submit(
    CardAction action,
    Emitter<CardSessionState> emit, {
    String text = '',
  }) async {
    final card = _unanswered;
    if (card == null || _isBusy) return;
    _isBusy = true;
    final outcome = await _reviews.answer(
      _runId,
      CardInput(
        action,
        mode: _session.modeOf(_turn),
        senseId: card.question.senseId,
        text: text,
        isHinted: card.hint.isNotEmpty,
        attempt: typedAttempts - card.attemptsLeft + 1,
      ).encode(),
    );
    final latest = _unanswered!;
    switch (outcome) {
      case ReviewScored(:final result):
        _session.record(_turn, result);
        emit(latest.copyWith(result: result, isWrong: false, isFailed: false));
      case ReviewRejected():
        emit(
          latest.copyWith(
            isWrong: true,
            isFailed: false,
            attemptsLeft: latest.attemptsLeft - 1,
          ),
        );
      case ReviewLost():
        if (await _words.findWord(card.question.wordId) == null) {
          await _advance(emit);
        } else {
          emit(latest.copyWith(isFailed: true));
        }
    }
    _isBusy = false;
  }

  List<SummaryWord> _named(List<String> wordIds) => [
    for (final wordId in wordIds)
      (wordId: wordId, headword: _headwords[wordId]!),
  ];

  Future<void> _advance(Emitter<CardSessionState> emit) async {
    for (var turn = _session.next(); turn != null; turn = _session.next()) {
      final word = await _words.findWord(turn.wordId);
      if (word == null) continue;
      final used = await _practice.senseOf(word, _exercise, _kind);
      if (used == null) continue;
      final question = cardQuestion(word, used);
      _turn = turn;
      _headwords[turn.wordId] = question.answer;
      _runId = await _reviews.open(turn.wordId, _exercise);
      final isScoredToday =
          _kind != SessionKind.repeat &&
          await _practice.isScoredToday(question.senseId);
      emit(
        CardSessionCard(
          question: question,
          number: _session.show(turn),
          total: _session.total,
          hintsLeft: hintLimit(question.answer),
          canChoose: _optionsFor(question, '') != null,
          isSecondLook: turn.isSecondLook,
          isScoredToday: isScoredToday,
        ),
      );
      return;
    }
    final (:full, :helped, :failed) = _session.summary;
    emit(
      CardSessionSummary(
        full: _named(full),
        helped: _named(helped),
        failed: _named(failed),
      ),
    );
  }
}
