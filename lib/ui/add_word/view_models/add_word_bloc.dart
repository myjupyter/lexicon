import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/analysis_result.dart';
import '../../../domain/models/language_model.dart';
import '../../../domain/use_cases/analyze_word.dart';

sealed class AddWordEvent {
  const AddWordEvent();
}

final class AddWordSubmitted extends AddWordEvent {
  const AddWordSubmitted(this.input);

  final String input;
}

final class AddWordInputChanged extends AddWordEvent {
  const AddWordInputChanged();
}

enum AddWordFailure {
  wrongLanguage,
  notAWord,
  tooLong,
  invalidOutput,
  network,
  rateLimited,
  invalidKey,
  missingKey,
  regionUnsupported,
  blocked,
  serverError,
  unexpected,
}

@immutable
sealed class AddWordState {
  const AddWordState();

  Object get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other is AddWordState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class AddWordEditing extends AddWordState {
  const AddWordEditing();
}

final class AddWordAnalyzing extends AddWordState {
  const AddWordAnalyzing();
}

final class AddWordMisspelled extends AddWordState {
  const AddWordMisspelled(this.suggestion);

  final String suggestion;

  @override
  Object get _fields => (runtimeType, suggestion);
}

final class AddWordFailed extends AddWordState {
  const AddWordFailed(this.failure);

  final AddWordFailure failure;

  @override
  Object get _fields => (runtimeType, failure);
}

final class AddWordCompleted extends AddWordState {
  const AddWordCompleted({required this.wordId, required this.wasAlreadySaved});

  final String wordId;
  final bool wasAlreadySaved;

  @override
  Object get _fields => (runtimeType, wordId, wasAlreadySaved);
}

class AddWordBloc extends Bloc<AddWordEvent, AddWordState> {
  AddWordBloc(this._analyzeWord) : super(const AddWordEditing()) {
    on<AddWordSubmitted>(_onSubmitted);
    on<AddWordInputChanged>(_onInputChanged);
  }

  final AnalyzeWord _analyzeWord;

  bool get _isLocked => state is AddWordAnalyzing || state is AddWordCompleted;

  void _onInputChanged(AddWordInputChanged event, Emitter<AddWordState> emit) {
    if (!_isLocked) emit(const AddWordEditing());
  }

  Future<void> _onSubmitted(
    AddWordSubmitted event,
    Emitter<AddWordState> emit,
  ) async {
    if (_isLocked || event.input.trim().isEmpty) return;
    emit(const AddWordAnalyzing());
    try {
      emit(_stateForResult(await _analyzeWord(event.input)));
    } on LanguageModelException catch (error) {
      emit(AddWordFailed(_failureForModel(error)));
    } on AnalyzeWordException catch (error) {
      emit(_stateForAnalysisError(error));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const AddWordFailed(AddWordFailure.unexpected));
    }
  }

  AddWordState _stateForResult(AnalysisResult result) => switch (result) {
    Analyzed(:final entry) => AddWordCompleted(
      wordId: entry.id,
      wasAlreadySaved: false,
    ),
    AlreadySaved(:final wordId) => AddWordCompleted(
      wordId: wordId,
      wasAlreadySaved: true,
    ),
    Misspelled(:final suggestion) => AddWordMisspelled(suggestion),
    WrongLanguage() => const AddWordFailed(AddWordFailure.wrongLanguage),
    NotAWord() => const AddWordFailed(AddWordFailure.notAWord),
  };

  AddWordFailure _failureForModel(LanguageModelException error) =>
      switch (error) {
        InvalidKey() => AddWordFailure.invalidKey,
        RateLimited() => AddWordFailure.rateLimited,
        RegionUnsupported() => AddWordFailure.regionUnsupported,
        Network() => AddWordFailure.network,
        Blocked() => AddWordFailure.blocked,
        Truncated() || EmptyResponse() => AddWordFailure.invalidOutput,
        ServerError() => AddWordFailure.serverError,
      };

  AddWordState _stateForAnalysisError(AnalyzeWordException error) =>
      switch (error) {
        EmptyInput() => const AddWordEditing(),
        InputTooLong() => const AddWordFailed(AddWordFailure.tooLong),
        MissingApiKey() => const AddWordFailed(AddWordFailure.missingKey),
        InvalidModelOutput() => const AddWordFailed(
          AddWordFailure.invalidOutput,
        ),
      };
}
