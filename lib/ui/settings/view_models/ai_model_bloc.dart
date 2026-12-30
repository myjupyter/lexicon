import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/server_address.dart';

sealed class AiModelEvent {
  const AiModelEvent();
}

final class AiModelOpened extends AiModelEvent {
  const AiModelOpened();
}

final class ProviderSelected extends AiModelEvent {
  const ProviderSelected(this.provider);

  final AiProvider provider;
}

final class AddressDialogOpened extends AiModelEvent {
  const AddressDialogOpened();
}

final class AddressSubmitted extends AiModelEvent {
  const AddressSubmitted(this.address);

  final String address;
}

final class ApiKeyDialogOpened extends AiModelEvent {
  const ApiKeyDialogOpened();
}

final class ApiKeySubmitted extends AiModelEvent {
  const ApiKeySubmitted(this.apiKey);

  final String apiKey;
}

final class ApiKeyRemoved extends AiModelEvent {
  const ApiKeyRemoved();
}

final class ModelListRequested extends AiModelEvent {
  const ModelListRequested();
}

final class ModelSelected extends AiModelEvent {
  const ModelSelected(this.modelId);

  final String modelId;
}

final class ConnectionCheckRequested extends AiModelEvent {
  const ConnectionCheckRequested();
}

enum ApiKeyStatus { idle, verifying, saved }

enum AddressStatus { idle, checking, saved }

@immutable
sealed class ModelList {
  const ModelList();
}

final class ModelListNotLoaded extends ModelList {
  const ModelListNotLoaded();
}

final class ModelListLoading extends ModelList {
  const ModelListLoading();
}

final class ModelListLoaded extends ModelList {
  const ModelListLoaded(this.modelIds);

  final List<String> modelIds;

  @override
  bool operator ==(Object other) =>
      other is ModelListLoaded && listEquals(other.modelIds, modelIds);

  @override
  int get hashCode => Object.hashAll(modelIds);
}

final class ModelListFailed extends ModelList {
  const ModelListFailed(this.error);

  final LanguageModelException error;

  @override
  bool operator ==(Object other) =>
      other is ModelListFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

@immutable
sealed class ConnectionCheck {
  const ConnectionCheck();
}

final class CheckNotRun extends ConnectionCheck {
  const CheckNotRun();
}

final class CheckRunning extends ConnectionCheck {
  const CheckRunning();
}

final class CheckSucceeded extends ConnectionCheck {
  const CheckSucceeded();
}

final class CheckFailed extends ConnectionCheck {
  const CheckFailed(this.error);

  final LanguageModelException error;

  @override
  bool operator ==(Object other) =>
      other is CheckFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

@immutable
class AiModelState {
  const AiModelState({
    this.provider,
    this.modelId,
    this.address,
    this.addressStatus = AddressStatus.idle,
    this.addressError,
    this.maskedApiKey,
    this.apiKeyStatus = ApiKeyStatus.idle,
    this.apiKeyError,
    this.models = const ModelListNotLoaded(),
    this.check = const CheckNotRun(),
  });

  final AiProvider? provider;
  final String? modelId;
  final String? address;
  final AddressStatus addressStatus;
  final Exception? addressError;
  final String? maskedApiKey;
  final ApiKeyStatus apiKeyStatus;
  final LanguageModelException? apiKeyError;
  final ModelList models;
  final ConnectionCheck check;

  bool get isLoading => provider == null;

  bool get hasApiKey => maskedApiKey != null;

  bool get isAddressMissing =>
      provider?.hasCustomAddress == true && address == null;

  bool get canListModels =>
      !isAddressMissing && (hasApiKey || provider?.requiresKey == false);

  bool get canCheck => canListModels && modelId != null;

  bool get isModelTyped => provider?.listsModels == false;

  bool get isModelUnlisted => switch (models) {
    ModelListLoaded(:final modelIds) when modelIds.isNotEmpty =>
      modelId != null && !modelIds.contains(modelId),
    _ => false,
  };

  AiModelState copyWith({
    String? modelId,
    ModelList? models,
    ConnectionCheck? check,
  }) => AiModelState(
    provider: provider,
    modelId: modelId ?? this.modelId,
    address: address,
    addressStatus: addressStatus,
    addressError: addressError,
    maskedApiKey: maskedApiKey,
    apiKeyStatus: apiKeyStatus,
    apiKeyError: apiKeyError,
    models: models ?? this.models,
    check: check ?? this.check,
  );

  AiModelState withApiKey(
    String? maskedApiKey, {
    ApiKeyStatus status = ApiKeyStatus.idle,
    LanguageModelException? error,
  }) => AiModelState(
    provider: provider,
    modelId: modelId,
    address: address,
    addressStatus: addressStatus,
    addressError: addressError,
    maskedApiKey: maskedApiKey,
    apiKeyStatus: status,
    apiKeyError: error,
    models: models,
    check: check,
  );

  AiModelState withAddressStatus(AddressStatus status, {Exception? error}) =>
      AiModelState(
        provider: provider,
        modelId: modelId,
        address: address,
        addressStatus: status,
        addressError: error,
        maskedApiKey: maskedApiKey,
        apiKeyStatus: apiKeyStatus,
        apiKeyError: apiKeyError,
        models: models,
        check: check,
      );

  Object get _fields => (
    provider,
    modelId,
    address,
    addressStatus,
    addressError,
    maskedApiKey,
    apiKeyStatus,
    apiKeyError,
    models,
    check,
  );

  @override
  bool operator ==(Object other) =>
      other is AiModelState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

class AiModelBloc extends Bloc<AiModelEvent, AiModelState> {
  AiModelBloc(this._settings) : super(const AiModelState()) {
    on<AiModelOpened>((event, emit) => _load(emit));
    on<ProviderSelected>(_onProviderSelected);
    on<AddressDialogOpened>(
      (event, emit) => emit(state.withAddressStatus(AddressStatus.idle)),
    );
    on<AddressSubmitted>(_onAddressSubmitted);
    on<ApiKeyDialogOpened>(
      (event, emit) => emit(state.withApiKey(state.maskedApiKey)),
    );
    on<ApiKeySubmitted>(_onApiKeySubmitted);
    on<ApiKeyRemoved>(_onApiKeyRemoved);
    on<ModelListRequested>(_onModelListRequested);
    on<ModelSelected>(_onModelSelected);
    on<ConnectionCheckRequested>(_onConnectionCheckRequested);
  }

  final SettingsRepository _settings;
  int _providerRevision = 0;
  int _listRevision = 0;
  int _checkRevision = 0;

  List<AiProvider> get providers => _settings.providers;

  Future<void> _onProviderSelected(
    ProviderSelected event,
    Emitter<AiModelState> emit,
  ) async {
    if (event.provider == state.provider) return;
    _providerRevision++;
    _discardPendingResults();
    await _settings.setProvider(event.provider);
    await _load(emit);
  }

  Future<void> _onAddressSubmitted(
    AddressSubmitted event,
    Emitter<AiModelState> emit,
  ) async {
    if (state.addressStatus == AddressStatus.checking) return;
    emit(state.withAddressStatus(AddressStatus.checking));
    final providerRevision = _providerRevision;
    try {
      await _settings.saveServerAddress(event.address);
    } on Exception catch (error, stackTrace) {
      if (error is! AddressException && error is! LanguageModelException) {
        addError(error, stackTrace);
      }
      if (providerRevision != _providerRevision) return;
      emit(state.withAddressStatus(AddressStatus.idle, error: error));
      return;
    }
    if (providerRevision != _providerRevision) return;
    _discardPendingResults();
    emit(state.withAddressStatus(AddressStatus.saved));
    await _load(emit);
  }

  Future<void> _load(Emitter<AiModelState> emit) async {
    emit(
      AiModelState(
        provider: await _settings.provider(),
        modelId: await _settings.modelId(),
        address: await _settings.serverAddress(),
        maskedApiKey: await _settings.maskedApiKey(),
      ),
    );
    add(const ModelListRequested());
  }

  Future<void> _onApiKeySubmitted(
    ApiKeySubmitted event,
    Emitter<AiModelState> emit,
  ) async {
    if (state.apiKeyStatus == ApiKeyStatus.verifying) return;
    emit(state.withApiKey(state.maskedApiKey, status: ApiKeyStatus.verifying));
    final providerRevision = _providerRevision;
    try {
      await _settings.saveApiKey(event.apiKey);
      final maskedApiKey = await _settings.maskedApiKey();
      if (providerRevision != _providerRevision) return;
      _discardPendingResults();
      emit(
        state
            .withApiKey(maskedApiKey, status: ApiKeyStatus.saved)
            .copyWith(
              models: const ModelListNotLoaded(),
              check: const CheckNotRun(),
            ),
      );
      add(const ModelListRequested());
    } on LanguageModelException catch (error) {
      if (providerRevision != _providerRevision) return;
      emit(state.withApiKey(state.maskedApiKey, error: error));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      if (providerRevision != _providerRevision) return;
      emit(state.withApiKey(state.maskedApiKey, error: const ServerError()));
    }
  }

  Future<void> _onApiKeyRemoved(
    ApiKeyRemoved event,
    Emitter<AiModelState> emit,
  ) async {
    await _settings.removeApiKey();
    _discardPendingResults();
    emit(
      state
          .withApiKey(null)
          .copyWith(
            models: const ModelListNotLoaded(),
            check: const CheckNotRun(),
          ),
    );
  }

  Future<void> _onModelListRequested(
    ModelListRequested event,
    Emitter<AiModelState> emit,
  ) async {
    if (!state.canListModels || state.isModelTyped) return;
    final revision = ++_listRevision;
    emit(state.copyWith(models: const ModelListLoading()));
    ModelList models;
    try {
      models = ModelListLoaded(await _settings.listTextModels());
    } on LanguageModelException catch (error) {
      models = ModelListFailed(error);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      models = const ModelListFailed(ServerError());
    }
    if (revision == _listRevision) emit(state.copyWith(models: models));
  }

  Future<void> _onModelSelected(
    ModelSelected event,
    Emitter<AiModelState> emit,
  ) async {
    await _settings.setModelId(event.modelId);
    if (event.modelId == state.modelId) return;
    _checkRevision++;
    emit(state.copyWith(modelId: event.modelId, check: const CheckNotRun()));
  }

  Future<void> _onConnectionCheckRequested(
    ConnectionCheckRequested event,
    Emitter<AiModelState> emit,
  ) async {
    if (!state.canCheck || state.check is CheckRunning) return;
    final revision = ++_checkRevision;
    emit(state.copyWith(check: const CheckRunning()));
    ConnectionCheck check;
    try {
      await _settings.checkConnection();
      check = const CheckSucceeded();
    } on LanguageModelException catch (error) {
      check = CheckFailed(error);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      check = const CheckFailed(ServerError());
    }
    if (revision == _checkRevision) emit(state.copyWith(check: check));
  }

  void _discardPendingResults() {
    _listRevision++;
    _checkRevision++;
  }
}
