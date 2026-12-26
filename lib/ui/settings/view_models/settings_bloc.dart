import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/language_model.dart';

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

final class ApiKeyDialogOpened extends SettingsEvent {
  const ApiKeyDialogOpened();
}

final class ApiKeySubmitted extends SettingsEvent {
  const ApiKeySubmitted(this.apiKey);

  final String apiKey;
}

final class ApiKeyRemoved extends SettingsEvent {
  const ApiKeyRemoved();
}

enum ApiKeyStatus { idle, verifying, saved }

@immutable
class SettingsState {
  const SettingsState({
    this.nativeLanguage,
    this.maskedApiKey,
    this.apiKeyStatus = ApiKeyStatus.idle,
    this.apiKeyError,
  });

  final Language? nativeLanguage;
  final String? maskedApiKey;
  final ApiKeyStatus apiKeyStatus;
  final LanguageModelException? apiKeyError;

  bool get isLoading => nativeLanguage == null;

  SettingsState withLanguage(Language language) => SettingsState(
    nativeLanguage: language,
    maskedApiKey: maskedApiKey,
    apiKeyStatus: apiKeyStatus,
    apiKeyError: apiKeyError,
  );

  SettingsState withApiKey(
    String? maskedApiKey, {
    ApiKeyStatus status = ApiKeyStatus.idle,
    LanguageModelException? error,
  }) => SettingsState(
    nativeLanguage: nativeLanguage,
    maskedApiKey: maskedApiKey,
    apiKeyStatus: status,
    apiKeyError: error,
  );

  Object get _fields =>
      (nativeLanguage, maskedApiKey, apiKeyStatus, apiKeyError);

  @override
  bool operator ==(Object other) =>
      other is SettingsState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._settings) : super(const SettingsState()) {
    on<SettingsOpened>(_onOpened);
    on<NativeLanguageSelected>(_onNativeLanguageSelected);
    on<ApiKeyDialogOpened>(
      (event, emit) => emit(state.withApiKey(state.maskedApiKey)),
    );
    on<ApiKeySubmitted>(_onApiKeySubmitted);
    on<ApiKeyRemoved>(_onApiKeyRemoved);
  }

  final SettingsRepository _settings;

  Future<void> _onOpened(
    SettingsOpened event,
    Emitter<SettingsState> emit,
  ) async {
    emit(
      SettingsState(
        nativeLanguage: await _settings.nativeLanguage(),
        maskedApiKey: await _settings.maskedApiKey(),
      ),
    );
  }

  Future<void> _onNativeLanguageSelected(
    NativeLanguageSelected event,
    Emitter<SettingsState> emit,
  ) async {
    await _settings.setNativeLanguage(event.language);
    emit(state.withLanguage(event.language));
  }

  Future<void> _onApiKeySubmitted(
    ApiKeySubmitted event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.apiKeyStatus == ApiKeyStatus.verifying) return;
    emit(state.withApiKey(state.maskedApiKey, status: ApiKeyStatus.verifying));
    try {
      await _settings.saveApiKey(event.apiKey);
      emit(
        state.withApiKey(
          await _settings.maskedApiKey(),
          status: ApiKeyStatus.saved,
        ),
      );
    } on LanguageModelException catch (error) {
      emit(state.withApiKey(state.maskedApiKey, error: error));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(state.withApiKey(state.maskedApiKey, error: const ServerError()));
    }
  }

  Future<void> _onApiKeyRemoved(
    ApiKeyRemoved event,
    Emitter<SettingsState> emit,
  ) async {
    await _settings.removeApiKey();
    emit(state.withApiKey(null));
  }
}
