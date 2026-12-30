import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language.dart';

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
  const SettingsState({this.nativeLanguage, this.provider});

  final Language? nativeLanguage;
  final AiProvider? provider;

  bool get isLoading => nativeLanguage == null;

  @override
  bool operator ==(Object other) =>
      other is SettingsState &&
      other.nativeLanguage == nativeLanguage &&
      other.provider == provider;

  @override
  int get hashCode => Object.hash(nativeLanguage, provider);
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
    final changes = _settings.providerChanges;
    final providerChanged = emit.forEach(
      changes.asyncMap((_) => _settings.provider()),
      onData: (provider) => SettingsState(
        nativeLanguage: state.nativeLanguage,
        provider: provider,
      ),
    );
    emit(
      SettingsState(
        nativeLanguage: await _settings.nativeLanguage(),
        provider: await _settings.provider(),
      ),
    );
    await providerChanged;
  }

  Future<void> _onNativeLanguageSelected(
    NativeLanguageSelected event,
    Emitter<SettingsState> emit,
  ) async {
    await _settings.setNativeLanguage(event.language);
    emit(
      SettingsState(nativeLanguage: event.language, provider: state.provider),
    );
  }
}
