import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/server_address.dart';
import 'package:lexicon/domain/models/theme_preference.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';

typedef AiClientFactory = AiClient Function(
  AiProvider provider,
  KeyStore keyStore,
);

class SettingsRepository {
  SettingsRepository({
    required this._preferences,
    required this._keyStores,
    required this._connect,
    this.providers = aiProviders,
  });

  static const _modelEntry = 'model_id';
  static const _providerEntry = 'ai_provider';
  static const _addressEntry = 'ai_server_address';
  static const _reachTimeout = Duration(seconds: 15);
  static const _nativeLanguageEntry = 'native_lang';
  static const _themeEntry = 'theme';
  static const _visibleKeyCharacters = 4;

  final SharedPreferencesAsync _preferences;
  final KeyStore Function(AiProvider provider) _keyStores;
  final AiClientFactory _connect;
  final List<AiProvider> providers;
  final _providerChanges = StreamController<void>.broadcast();

  Stream<void> get providerChanges => _providerChanges.stream;

  Future<Language> nativeLanguage() async {
    final code = await _preferences.getString(_nativeLanguageEntry);
    return code == null ? Language.ru : Language.fromCode(code);
  }

  Future<void> setNativeLanguage(Language language) =>
      _preferences.setString(_nativeLanguageEntry, language.code);

  Future<ThemePreference> themePreference() async {
    final name = await _preferences.getString(_themeEntry);
    return ThemePreference.values.asNameMap()[name] ?? ThemePreference.system;
  }

  Future<void> setThemePreference(ThemePreference preference) =>
      _preferences.setString(_themeEntry, preference.name);

  Future<AiProvider> provider() async {
    final id = await _preferences.getString(_providerEntry);
    return providers.firstWhere(
      (each) => each.id == id,
      orElse: () => geminiProvider,
    );
  }

  Future<void> setProvider(AiProvider selected) async {
    await _preferences.setString(_providerEntry, selected.id);
    _providerChanges.add(null);
  }

  Future<String?> modelId() async => _modelIdOf(await provider());

  Future<void> setModelId(String modelId) async {
    await _preferences.setString(_modelEntryOf(await provider()), modelId);
    _providerChanges.add(null);
  }

  Future<bool> isAiSetUp() async => await session() != null;

  Future<String?> serverAddress() => _preferences.getString(_addressEntry);

  Future<void> saveServerAddress(String input) async {
    final selected = await provider();
    if (!selected.hasCustomAddress) return;
    final address = parseServerAddress(input);
    await _reach(selected.at(address, timeout: _reachTimeout));
    if (address != await serverAddress()) {
      await _keyStores(selected).delete();
      await _preferences.remove(_modelEntryOf(selected));
      await _preferences.setString(_addressEntry, address);
    }
    _providerChanges.add(null);
  }

  Future<ModelSession?> session() async {
    final selected = await _resolved(await provider());
    if (selected == null) return null;
    final apiKey = await _keyStores(selected).read();
    final modelId = await _modelIdOf(selected);
    if (modelId == null || (selected.requiresKey && apiKey == null)) {
      return null;
    }
    return ModelSession(
      model: _connect(selected, _HeldKey(apiKey)),
      modelId: modelId,
    );
  }

  Future<List<String>> listTextModels() async =>
      (await _client(await _required())).listTextModels();

  Future<void> checkConnection() async {
    final selected = await _required();
    final modelId = await _modelIdOf(selected);
    if (modelId == null) throw const ModelUnavailable();
    await (await _client(selected)).checkModel(modelId);
    _providerChanges.add(null);
  }

  Future<String?> maskedApiKey() async {
    final apiKey = await _keyStores(await provider()).read();
    if (apiKey == null) return null;
    final isLongEnough = apiKey.length > _visibleKeyCharacters;
    final visiblePart = isLongEnough
        ? apiKey.substring(apiKey.length - _visibleKeyCharacters)
        : '';
    return '••••$visiblePart';
  }

  Future<void> saveApiKey(String apiKey) async {
    final selected = await _required();
    final trimmedKey = apiKey.trim();
    try {
      await (await _client(selected)).verifyKey(trimmedKey);
    } on ModelUnavailable {
      if (!selected.hasCustomAddress) rethrow;
    }
    if (selected.hasCustomAddress &&
        selected.baseUrl != await serverAddress()) {
      return;
    }
    await _keyStores(selected).write(trimmedKey);
    _providerChanges.add(null);
  }

  Future<void> removeApiKey() async => _keyStores(await provider()).delete();

  Future<AiProvider?> _resolved(AiProvider selected) async {
    if (!selected.hasCustomAddress) return selected;
    final address = await serverAddress();
    return address == null ? null : selected.at(address);
  }

  Future<AiProvider> _required() async =>
      await _resolved(await provider()) ?? (throw const Network());

  Future<void> _reach(AiProvider server) async {
    try {
      await _connect(server, _HeldKey(null)).listTextModels();
    } on Network {
      rethrow;
    } on EmptyResponse {
      throw const IncompatibleAddress();
    } on LanguageModelException {
      return;
    }
  }

  Future<AiClient> _client(AiProvider selected) async =>
      _connect(selected, _HeldKey(await _keyStores(selected).read()));

  Future<String?> _modelIdOf(AiProvider selected) async =>
      await _preferences.getString(_modelEntryOf(selected)) ??
      selected.defaultModelId;

  String _modelEntryOf(AiProvider selected) => selected.id == geminiProvider.id
      ? _modelEntry
      : '${_modelEntry}_${selected.id}';
}

class _HeldKey implements KeyStore {
  _HeldKey(this._apiKey);

  String? _apiKey;

  @override
  Future<String?> read() async => _apiKey;

  @override
  Future<void> write(String apiKey) async => _apiKey = apiKey;

  @override
  Future<void> delete() async => _apiKey = null;
}
