import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/use_cases/word_queue.dart';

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

enum AddWordFailure { tooLong, unexpected }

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

final class AddWordSaving extends AddWordState {
  const AddWordSaving();
}

final class AddWordFailed extends AddWordState {
  const AddWordFailed(this.failure);

  final AddWordFailure failure;

  @override
  Object get _fields => (runtimeType, failure);
}

final class AddWordCompleted extends AddWordState {
  const AddWordCompleted({
    required this.wordId,
    this.wasAlreadySaved = false,
    this.needsApiKey = false,
  });

  final String wordId;
  final bool wasAlreadySaved;
  final bool needsApiKey;

  @override
  Object get _fields => (runtimeType, wordId, wasAlreadySaved, needsApiKey);
}

class AddWordBloc extends Bloc<AddWordEvent, AddWordState> {
  AddWordBloc(this._queue) : super(const AddWordEditing()) {
    on<AddWordSubmitted>(_onSubmitted);
    on<AddWordInputChanged>(_onInputChanged);
  }

  final WordQueue _queue;

  bool get _isLocked => state is AddWordSaving || state is AddWordCompleted;

  void _onInputChanged(AddWordInputChanged event, Emitter<AddWordState> emit) {
    if (!_isLocked) emit(const AddWordEditing());
  }

  Future<void> _onSubmitted(
    AddWordSubmitted event,
    Emitter<AddWordState> emit,
  ) async {
    if (_isLocked || event.input.trim().isEmpty) return;
    emit(const AddWordSaving());
    try {
      final added = await _queue.add(event.input);
      emit(
        AddWordCompleted(
          wordId: added.wordId,
          wasAlreadySaved: added.wasAlreadySaved,
          needsApiKey: added.needsApiKey,
        ),
      );
    } on AddWordException catch (error) {
      emit(switch (error) {
        EmptyInput() => const AddWordEditing(),
        InputTooLong() => const AddWordFailed(AddWordFailure.tooLong),
      });
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const AddWordFailed(AddWordFailure.unexpected));
    }
  }
}
