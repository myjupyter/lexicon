import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

sealed class AppEvent {
  const AppEvent();
}

final class AppResumed extends AppEvent {
  const AppResumed();
}

final class _ReminderOpened extends AppEvent {
  const _ReminderOpened();
}

class PracticeRequest {
  const PracticeRequest(this.language);

  final Language language;
}

class AppState {
  const AppState([this.practice]);

  final PracticeRequest? practice;
}

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc({
    required this._languages,
    required this._queue,
    required Reminders reminders,
  }) : super(const AppState()) {
    on<AppResumed>((event, emit) => _queue.wake());
    on<_ReminderOpened>(_onReminderOpened);
    _reminderTaps = reminders.opened.listen(
      (_) => add(const _ReminderOpened()),
    );
  }

  final LanguageRepository _languages;
  final WordQueue _queue;
  late final StreamSubscription<void> _reminderTaps;

  @override
  Future<void> close() async {
    unawaited(_reminderTaps.cancel());
    return super.close();
  }

  Future<void> _onReminderOpened(
    _ReminderOpened event,
    Emitter<AppState> emit,
  ) async {
    final active = (await _languages.selection()).active;
    if (active != null) emit(AppState(PracticeRequest(active)));
  }
}
