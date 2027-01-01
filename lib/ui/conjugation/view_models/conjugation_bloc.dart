import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

sealed class ConjugationEvent {
  const ConjugationEvent();
}

final class ConjugationRequested extends ConjugationEvent {
  const ConjugationRequested();
}

final class ConjugationRetryRequested extends ConjugationEvent {
  const ConjugationRetryRequested();
}

@immutable
sealed class ConjugationState {
  const ConjugationState();

  Object? get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other is ConjugationState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class ConjugationLoading extends ConjugationState {
  const ConjugationLoading();
}

final class ConjugationUnavailable extends ConjugationState {
  const ConjugationUnavailable();
}

/// The word got its stable id while the screen was open.
final class ConjugationRekeyed extends ConjugationState {
  const ConjugationRekeyed(this.wordId);

  final String wordId;

  @override
  Object? get _fields => (runtimeType, wordId);
}

final class ConjugationPending extends ConjugationState {
  const ConjugationPending(this.lemma, this.language, {this.run});

  final String lemma;
  final Language language;
  final PipelineRun? run;

  @override
  Object? get _fields => (lemma, language, run);
}

final class ConjugationReady extends ConjugationState {
  const ConjugationReady(this.lemma, this.tenses);

  final String lemma;
  final List<Tense> tenses;

  @override
  Object? get _fields => (lemma, Object.hashAll(tenses));
}

class ConjugationBloc extends Bloc<ConjugationEvent, ConjugationState> {
  ConjugationBloc({
    required this._words,
    required this._queue,
    required this._wordId,
    required this.groupIndex,
  }) : super(const ConjugationLoading()) {
    on<ConjugationRequested>(_onRequested);
    on<ConjugationRetryRequested>(
      (event, emit) => _queue.retryConjugation(_wordId),
    );
  }

  final WordRepository _words;
  final WordQueue _queue;
  final String _wordId;
  final int groupIndex;

  Future<void> _onRequested(
    ConjugationRequested event,
    Emitter<ConjugationState> emit,
  ) async {
    await _queue.requestConjugation(_wordId, groupIndex);
    await emit.forEach(
      _words.watchWord(_wordId, pipeline: conjugatePipeline),
      onData: _stateFor,
    );
  }

  ConjugationState _stateFor(SavedWord? saved) {
    if (saved == null) {
      final currentId = _words.currentId(_wordId);
      return currentId == _wordId
          ? const ConjugationUnavailable()
          : ConjugationRekeyed(currentId);
    }
    final word = saved.word;
    final group = word.groups[groupIndex];
    final builder = conjugationFor(word.studiedLanguage, group);
    if (builder == null) return const ConjugationUnavailable();
    final fetched = group.conjugation;
    if (fetched == null && builder.requestedTables.isNotEmpty) {
      return ConjugationPending(
        word.headword,
        word.studiedLanguage,
        run: saved.isFinished ? null : saved.run,
      );
    }
    return ConjugationReady(
      word.headword,
      builder.build(
        lemma: word.headword,
        details: group.details!,
        transcription: group.transcription,
        fetched: fetched ?? const {},
      ),
    );
  }
}
