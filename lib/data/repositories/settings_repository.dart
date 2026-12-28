import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/language.dart';
import '../../domain/models/language_model.dart';
import '../../domain/models/theme_preference.dart';
import '../services/local_storage/key_store.dart';

class SettingsRepository {
  SettingsRepository({
    required this._preferences,
    required this._keyStore,
    required this._keyVerifier,
    required this._modelCatalog,
  });

  static const defaultModelId = 'gemini-3.5-flash-lite';
  static const _modelEntry = 'model_id';
  static const _nativeLanguageEntry = 'native_lang';
  static const _themeEntry = 'theme';
  static const _visibleKeyCharacters = 4;

  final SharedPreferencesAsync _preferences;
  final KeyStore _keyStore;
  final ApiKeyVerifier _keyVerifier;
  final ModelCatalog _modelCatalog;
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

  Future<String> modelId() async =>
      await _preferences.getString(_modelEntry) ?? defaultModelId;

  Future<void> setModelId(String modelId) async {
    await _preferences.setString(_modelEntry, modelId);
    _providerChanges.add(null);
  }

  Future<List<String>> listTextModels() => _modelCatalog.listTextModels();

  Future<void> checkConnection() async {
    await _modelCatalog.checkModel(await modelId());
    _providerChanges.add(null);
  }

  Future<bool> hasApiKey() async => await _keyStore.read() != null;

  Future<String?> maskedApiKey() async {
    final apiKey = await _keyStore.read();
    if (apiKey == null) return null;
    final isLongEnough = apiKey.length > _visibleKeyCharacters;
    final visiblePart = isLongEnough
        ? apiKey.substring(apiKey.length - _visibleKeyCharacters)
        : '';
    return '••••$visiblePart';
  }

  Future<void> saveApiKey(String apiKey) async {
    final trimmedKey = apiKey.trim();
    await _keyVerifier.verifyKey(trimmedKey);
    await _keyStore.write(trimmedKey);
    _providerChanges.add(null);
  }

  Future<void> removeApiKey() => _keyStore.delete();
}
