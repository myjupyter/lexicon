import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/language.dart';

sealed class SettingsEvent {
  const SettingsEvent();
}

final class SettingsOpened extends SettingsEvent {
  const SettingsOpened();
}

final class NativeLanguageSelected extends SettingsEvent {
  const NativeLanguageSelected(this.language);

  final Language language;
}

@immutable
class SettingsState {
  const SettingsState({this.nativeLanguage});

  final Language? nativeLanguage;

  bool get isLoading => nativeLanguage == null;

  @override
  bool operator ==(Object other) =>
      other is SettingsState && other.nativeLanguage == nativeLanguage;

  @override
  int get hashCode => nativeLanguage.hashCode;
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._settings) : super(const SettingsState()) {
    on<SettingsOpened>(_onOpened);
    on<NativeLanguageSelected>(_onNativeLanguageSelected);
  }

  final SettingsRepository _settings;

  Future<void> _onOpened(
    SettingsOpened event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsState(nativeLanguage: await _settings.nativeLanguage()));
  }

  Future<void> _onNativeLanguageSelected(
    NativeLanguageSelected event,
    Emitter<SettingsState> emit,
  ) async {
    await _settings.setNativeLanguage(event.language);
    emit(SettingsState(nativeLanguage: event.language));
  }
}
