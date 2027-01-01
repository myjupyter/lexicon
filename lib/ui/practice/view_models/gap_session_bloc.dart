import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_check.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_preparation.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice_session.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/domain/use_cases/practice/sense_selection.dart';
import 'package:lexicon/ui/practice/view_models/session_results.dart';

sealed class GapSessionEvent {
  const GapSessionEvent();
}

final class GapSessionRequested extends GapSessionEvent {
  const GapSessionRequested();
}

final class GapSessionStarted extends GapSessionEvent {
  const GapSessionStarted();
}

final class GapAnswerChecked extends GapSessionEvent {
  const GapAnswerChecked(this.input);

  final String input;
}

final class TranslationRequested extends GapSessionEvent {
  const TranslationRequested();
}

final class GapChoiceRequested extends GapSessionEvent {
  const GapChoiceRequested();
}

final class GapOptionChosen extends GapSessionEvent {
  const GapOptionChosen(this.option);

  final String option;
}

final class GapAnswerRevealed extends GapSessionEvent {
  const GapAnswerRevealed();
}

final class NextGapRequested extends GapSessionEvent {
  const NextGapRequested();
}

@immutable
sealed class GapSessionState {
  const GapSessionState();

  Object get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      (other as GapSessionState)._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class GapSessionLoading extends GapSessionState {
  const GapSessionLoading();
}

typedef PreparedWord = ({
  String headword,
  PartOfSpeech partOfSpeech,
  String meaning,
});

final class GapSessionPreparing extends GapSessionState {
  const GapSessionPreparing(
    this.words, {
    this.isReady = false,
    this.leftOut = 0,
  });

  final List<PreparedWord> words;
  final bool isReady;
  final int leftOut;

  @override
  Object get _fields => (words.join('\n'), isReady, leftOut);
}

final class GapSessionFailed extends GapSessionState {
  const GapSessionFailed(this.error);

  final StepError error;

  @override
  Object get _fields => error;
}

final class GapSessionCard extends GapSessionState {
  const GapSessionCard({
    required this.task,
    required this.partOfSpeech,
    required this.headword,
    required this.transcription,
    required this.showsTranslation,
    required this.number,
    required this.total,
    this.isSecondLook = false,
    this.isScoredToday = false,
    this.clue,
    this.options,
    this.isWrong = false,
    this.isWrongForm = false,
    this.isFailed = false,
    this.attemptsLeft = typedAttempts,
    this.result,
  });

  final GapTask task;
  final PartOfSpeech partOfSpeech;
  final String headword;
  final String transcription;
  final bool showsTranslation;
  final int number;
  final int total;
  final bool isSecondLook;
  final bool isScoredToday;
  final String? clue;
  final List<String>? options;
  final bool isWrong;
  final bool isWrongForm;
  final bool isFailed;
  final int attemptsLeft;
  final ReviewResult? result;

  GapSessionCard copyWith({
    String? clue,
    List<String>? options,
    bool? isWrong,
    bool? isWrongForm,
    bool? isFailed,
    int? attemptsLeft,
    ReviewResult? result,
  }) => GapSessionCard(
    task: task,
    partOfSpeech: partOfSpeech,
    headword: headword,
    transcription: transcription,
    showsTranslation: showsTranslation,
    number: number,
    total: total,
    isSecondLook: isSecondLook,
    isScoredToday: isScoredToday,
    clue: clue ?? this.clue,
    options: options ?? this.options,
    isWrong: isWrong ?? this.isWrong,
    isWrongForm: isWrongForm ?? this.isWrongForm,
    isFailed: isFailed ?? this.isFailed,
    attemptsLeft: attemptsLeft ?? this.attemptsLeft,
    result: result ?? this.result,
  );

  @override
  Object get _fields => (
    task,
    (partOfSpeech, headword, transcription, showsTranslation),
    number,
    total,
    isSecondLook,
    isScoredToday,
    clue,
    options?.join('\n'),
    isWrong,
    isWrongForm,
    isFailed,
    attemptsLeft,
    result,
  );
}

final class GapSessionSummary extends GapSessionState
    implements SessionResults {
  const GapSessionSummary({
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

  @override
  Object get _fields => [full, helped, failed].map((words) => '$words').join();
}

class GapSessionBloc extends Bloc<GapSessionEvent, GapSessionState> {
  GapSessionBloc({
    required this._practice,
    required this._reviews,
    required this._gaps,
    required this._words,
    required this._languages,
    required this.language,
    required this._kind,
    Random? random,
  }) : _random = random ?? Random(),
       super(const GapSessionLoading()) {
    on<GapSessionRequested>(_onRequested);
    on<GapSessionStarted>(_onStarted);
    on<GapAnswerChecked>(_onChecked);
    on<TranslationRequested>(_onTranslationRequested);
    on<GapChoiceRequested>(_onChoiceRequested);
    on<GapOptionChosen>(
      (event, emit) => _submit(GapAction.chosen, emit, text: event.option),
    );
    on<GapAnswerRevealed>((event, emit) => _submit(GapAction.revealed, emit));
    on<NextGapRequested>(_onNextRequested);
  }

  static const _exercise = ExerciseType.gaps;

  final Practice _practice;
  final Reviews _reviews;
  final GapPreparation _gaps;
  final WordRepository _words;
  final LanguageRepository _languages;
  final Language language;
  final SessionKind _kind;
  final Random _random;
  final _tasks = <String, GapTask>{};
  final _headwords = <String, String>{};
  List<String>? _wordIds;
  Preparation? _preparation;
  late PracticeSession _session;
  late SessionTurn _turn;
  late Word _word;
  late UsedSense _used;
  late String _runId;
  bool _isBusy = false;

  @override
  Future<void> close() {
    unawaited(_preparation?.cancel());
    return super.close();
  }

  Future<void> _onRequested(
    GapSessionRequested event,
    Emitter<GapSessionState> emit,
  ) async {
    final canPrepare = state is GapSessionLoading || state is GapSessionFailed;
    if (_isBusy || !canPrepare) return;
    _isBusy = true;
    await _prepare(emit);
    _isBusy = false;
  }

  Future<void> _prepare(Emitter<GapSessionState> emit) async {
    final wordIds = _wordIds ??= await _practice.compose(
      _exercise,
      language,
      _kind,
    );
    final prepared = <String, PreparedWord>{};
    final asked = <AskedWord>[];
    for (final wordId in wordIds) {
      final word = await _words.findWord(wordId);
      if (word == null) continue;
      final used = await _practice.senseOf(word, _exercise, _kind);
      if (used == null) continue;
      prepared[wordId] = (
        headword: word.headword,
        partOfSpeech: used.group.partOfSpeech,
        meaning: used.sense.translations.isEmpty
            ? used.sense.meaning
            : used.sense.translations.join(', '),
      );
      asked.add((wordId: wordId, senseId: used.sense.id));
    }
    final level = (await _languages.selection()).levels[language];
    if (emit.isDone) return;
    if (prepared.isEmpty) {
      emit(const GapSessionSummary());
      return;
    }
    final listed = prepared.keys.toList()..shuffle(_random);
    emit(GapSessionPreparing([for (final id in listed) prepared[id]!]));
    final preparation = _preparation = _gaps.prepare(
      language,
      asked,
      level: level,
    );
    final result = await preparation.result;
    if (emit.isDone) return;
    switch (result) {
      case PreparationReady(:final tasks):
        _tasks.addAll({for (final task in tasks) task.wordId: task});
        _headwords.addAll({
          for (final MapEntry(:key, :value) in prepared.entries)
            key: value.headword,
        });
        _session = PracticeSession([
          for (final wordId in prepared.keys)
            if (_tasks.containsKey(wordId)) wordId,
        ], kind: _kind);
        emit(
          GapSessionPreparing(
            [
              for (final id in listed)
                if (_tasks.containsKey(id)) prepared[id]!,
            ],
            isReady: true,
            leftOut: prepared.length - _session.total,
          ),
        );
      case PreparationFailed(:final error):
        emit(GapSessionFailed(error));
      case PreparationCancelled():
    }
  }

  Future<void> _onStarted(
    GapSessionStarted event,
    Emitter<GapSessionState> emit,
  ) async {
    final current = state;
    if (_isBusy || current is! GapSessionPreparing || !current.isReady) return;
    _isBusy = true;
    await _advance(emit);
    _isBusy = false;
  }

  Future<void> _onChecked(
    GapAnswerChecked event,
    Emitter<GapSessionState> emit,
  ) async {
    if (event.input.trim().isEmpty) return;
    await _submit(GapAction.typed, emit, text: event.input);
  }

  void _onTranslationRequested(
    TranslationRequested event,
    Emitter<GapSessionState> emit,
  ) {
    final card = _unanswered;
    if (card == null) return;
    emit(
      card.copyWith(
        clue: senseClue(_word, _used, alsoHidden: [card.task.answer]),
      ),
    );
  }

  void _onChoiceRequested(
    GapChoiceRequested event,
    Emitter<GapSessionState> emit,
  ) {
    final card = _unanswered;
    if (card == null || card.options != null) return;
    emit(
      card.copyWith(
        options: [card.task.answer, ...card.task.distractors]..shuffle(_random),
      ),
    );
  }

  Future<void> _onNextRequested(
    NextGapRequested event,
    Emitter<GapSessionState> emit,
  ) async {
    final card = state;
    if (_isBusy || card is! GapSessionCard || card.result == null) return;
    _isBusy = true;
    await _advance(emit);
    _isBusy = false;
  }

  GapSessionCard? get _unanswered => switch (state) {
    final GapSessionCard card when card.result == null => card,
    _ => null,
  };

  Future<void> _submit(
    GapAction action,
    Emitter<GapSessionState> emit, {
    String text = '',
  }) async {
    final card = _unanswered;
    if (card == null || _isBusy) return;
    _isBusy = true;
    final outcome = await _reviews.answer(
      _runId,
      GapInput(
        action,
        mode: _session.modeOf(_turn),
        senseId: card.task.senseId,
        answer: card.task.answer,
        text: text,
        isTranslated: card.clue != null,
        attempt: typedAttempts - card.attemptsLeft + 1,
      ).encode(),
    );
    final latest = _unanswered!;
    switch (outcome) {
      case ReviewScored(:final result):
        _session.record(_turn, result);
        emit(
          latest.copyWith(
            result: result,
            isWrong: false,
            isWrongForm: false,
            isFailed: false,
          ),
        );
      case ReviewRejected(:final isWrongForm):
        emit(
          latest.copyWith(
            isWrong: !isWrongForm,
            isWrongForm: isWrongForm,
            isFailed: false,
            attemptsLeft: latest.attemptsLeft - (isWrongForm ? 0 : 1),
          ),
        );
      case ReviewLost():
        if (await _words.findWord(card.task.wordId) == null) {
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

  Future<void> _advance(Emitter<GapSessionState> emit) async {
    for (var turn = _session.next(); turn != null; turn = _session.next()) {
      final word = await _words.findWord(turn.wordId);
      if (word == null) continue;
      final task = _tasks[turn.wordId]!;
      final used = senseById(word, task.senseId);
      if (used == null) continue;
      _turn = turn;
      _word = word;
      _used = used;
      _runId = await _reviews.open(turn.wordId, _exercise);
      final isScoredToday =
          _kind != SessionKind.repeat &&
          await _practice.isScoredToday(task.senseId);
      emit(
        GapSessionCard(
          task: task,
          partOfSpeech: used.group.partOfSpeech,
          headword: word.headword,
          transcription: used.group.transcription,
          showsTranslation: word.nativeLanguage != word.studiedLanguage,
          number: _session.show(turn),
          total: _session.total,
          isSecondLook: turn.isSecondLook,
          isScoredToday: isScoredToday,
        ),
      );
      return;
    }
    final (:full, :helped, :failed) = _session.summary;
    emit(
      GapSessionSummary(
        full: _named(full),
        helped: _named(helped),
        failed: _named(failed),
      ),
    );
  }
}
