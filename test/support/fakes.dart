import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/key_store.dart';
import 'package:lexicon/domain/analysis_result.dart';
import 'package:lexicon/domain/language_model.dart';
import 'package:lexicon/domain/word_entry.dart';
import 'package:lexicon/services/settings_service.dart';
import 'package:lexicon/services/word_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeKeyStore implements KeyStore {
  FakeKeyStore([this.apiKey]);

  String? apiKey;

  @override
  Future<String?> read() async => apiKey;

  @override
  Future<void> write(String apiKey) async => this.apiKey = apiKey;

  @override
  Future<void> delete() async => apiKey = null;
}

class FakeKeyVerifier implements ApiKeyVerifier {
  LanguageModelException? failure;

  @override
  Future<void> verifyKey(String apiKey) async {
    if (failure case final failure?) throw failure;
  }
}

class FakePreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

SettingsService fakeSettings({String? apiKey = 'secret-1234'}) =>
    SettingsService(
      preferences: FakePreferences(),
      keyStore: FakeKeyStore(apiKey),
      keyVerifier: FakeKeyVerifier(),
    );

class FakeWordService extends Fake implements WordService {
  FakeWordService([List<WordEntry> words = const []]) : words = [...words];

  final List<WordEntry> words;
  final analyzedInputs = <String>[];
  Future<AnalysisResult> Function(String input)? onAnalyze;

  @override
  Future<List<WordEntry>> listWords() async => [...words];

  @override
  Future<WordEntry?> findWord(String id) async =>
      words.where((word) => word.id == id).firstOrNull;

  @override
  Future<void> deleteWord(String id) async =>
      words.removeWhere((word) => word.id == id);

  @override
  Future<AnalysisResult> analyze(String input) async {
    analyzedInputs.add(input);
    final result = await onAnalyze!(input);
    if (result is Analyzed) words.insert(0, result.entry);
    return result;
  }
}
