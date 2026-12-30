import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/language_selection.dart';

sealed class LanguagesEvent {
  const LanguagesEvent();
}

final class LanguagesRequested extends LanguagesEvent {
  const LanguagesRequested();
}

final class LanguagesChosen extends LanguagesEvent {
  const LanguagesChosen(this.languages);

  final Set<Language> languages;
}

final class LanguageActivated extends LanguagesEvent {
  const LanguageActivated(this.language);

  final Language language;
}

final class LanguageLevelSet extends LanguagesEvent {
  const LanguageLevelSet(this.language, this.level);

  final Language language;
  final LanguageLevel? level;
}

@immutable
class LanguagesState {
  const LanguagesState([this.selection]);

  final LanguageSelection? selection;

  @override
  bool operator ==(Object other) =>
      other is LanguagesState && other.selection == selection;

  @override
  int get hashCode => selection.hashCode;
}

class LanguagesBloc extends Bloc<LanguagesEvent, LanguagesState> {
  LanguagesBloc(this._languages) : super(const LanguagesState()) {
    on<LanguagesRequested>(_onRequested);
    on<LanguagesChosen>((event, emit) => _languages.choose(event.languages));
    on<LanguageActivated>((event, emit) => _languages.activate(event.language));
    on<LanguageLevelSet>(
      (event, emit) => _languages.setLevel(event.language, event.level),
    );
  }

  final LanguageRepository _languages;

  Future<void> _onRequested(
    LanguagesRequested event,
    Emitter<LanguagesState> emit,
  ) async {
    final followed = emit.forEach(
      _languages.changes,
      onData: LanguagesState.new,
    );
    emit(LanguagesState(await _languages.selection()));
    await followed;
  }
}
