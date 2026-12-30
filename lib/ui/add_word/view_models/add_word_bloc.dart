import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

sealed class AddWordEvent {
  const AddWordEvent();
}

final class AddWordOpened extends AddWordEvent {
  const AddWordOpened();
}

final class AddWordSubmitted extends AddWordEvent {
  const AddWordSubmitted(this.input);

  final String input;
}

final class AddWordInputChanged extends AddWordEvent {
  const AddWordInputChanged(this.input);

  final String input;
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
  const AddWordEditing({this.restored = ''});

  /// The word left unfinished the last time.
  final String restored;

  @override
  Object get _fields => (runtimeType, restored);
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
    this.needsAiSetup = false,
  });

  final String wordId;
  final bool wasAlreadySaved;
  final bool needsAiSetup;

  @override
  Object get _fields => (runtimeType, wordId, wasAlreadySaved, needsAiSetup);
}

class AddWordBloc extends Bloc<AddWordEvent, AddWordState> {
  AddWordBloc({
    required this._language,
    required this._queue,
    required this._drafts,
  }) : super(const AddWordEditing()) {
    on<AddWordOpened>(_onOpened);
    on<AddWordSubmitted>(_onSubmitted);
    on<AddWordInputChanged>(_onInputChanged);
  }

  final Language _language;
  final WordQueue _queue;
  final DraftRepository _drafts;
  bool _hasInput = false;

  bool get _isLocked => state is AddWordSaving || state is AddWordCompleted;

  Future<void> _onOpened(
    AddWordOpened event,
    Emitter<AddWordState> emit,
  ) async {
    final word = await _drafts.word(_language);
    if (!_hasInput && !_isLocked) emit(AddWordEditing(restored: word));
  }

  Future<void> _onInputChanged(
    AddWordInputChanged event,
    Emitter<AddWordState> emit,
  ) async {
    if (_isLocked) return;
    _hasInput = true;
    emit(const AddWordEditing());
    await _drafts.saveWord(_language, event.input);
  }

  /// A later word must survive an earlier one being accepted.
  Future<void> _clearDraft(String accepted) async {
    try {
      if (await _drafts.word(_language) == accepted) {
        await _drafts.saveWord(_language, '');
      }
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  Future<void> _onSubmitted(
    AddWordSubmitted event,
    Emitter<AddWordState> emit,
  ) async {
    if (_isLocked || event.input.trim().isEmpty) return;
    emit(const AddWordSaving());
    try {
      final added = await _queue.add(event.input);
      await _clearDraft(event.input);
      emit(
        AddWordCompleted(
          wordId: added.wordId,
          wasAlreadySaved: added.wasAlreadySaved,
          needsAiSetup: added.needsAiSetup,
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
