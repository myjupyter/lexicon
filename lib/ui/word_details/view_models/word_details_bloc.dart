import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/word_entry.dart';

sealed class WordDetailsEvent {
  const WordDetailsEvent();
}

final class WordDetailsRequested extends WordDetailsEvent {
  const WordDetailsRequested();
}

final class WordDeletionConfirmed extends WordDetailsEvent {
  const WordDeletionConfirmed();
}

@immutable
sealed class WordDetailsState {
  const WordDetailsState();

  Object? get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other is WordDetailsState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class WordDetailsLoading extends WordDetailsState {
  const WordDetailsLoading();
}

final class WordDetailsLoaded extends WordDetailsState {
  const WordDetailsLoaded(this.entry);

  final WordEntry entry;

  @override
  Object? get _fields => entry;
}

final class WordDetailsMissing extends WordDetailsState {
  const WordDetailsMissing();
}

final class WordDetailsDeleted extends WordDetailsState {
  const WordDetailsDeleted();
}

class WordDetailsBloc extends Bloc<WordDetailsEvent, WordDetailsState> {
  WordDetailsBloc({required this._words, required this._wordId})
    : super(const WordDetailsLoading()) {
    on<WordDetailsRequested>(_onRequested);
    on<WordDeletionConfirmed>(_onDeletionConfirmed);
  }

  final WordRepository _words;
  final String _wordId;

  Future<void> _onRequested(
    WordDetailsRequested event,
    Emitter<WordDetailsState> emit,
  ) async {
    final entry = await _words.findById(_wordId);
    emit(entry == null ? const WordDetailsMissing() : WordDetailsLoaded(entry));
  }

  Future<void> _onDeletionConfirmed(
    WordDeletionConfirmed event,
    Emitter<WordDetailsState> emit,
  ) async {
    await _words.delete(_wordId);
    emit(const WordDetailsDeleted());
  }
}
