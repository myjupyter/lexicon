import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/key_store.dart';
import 'package:lexicon/domain/models/analysis_result.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/word_entry.dart';
import 'package:lexicon/domain/use_cases/analyze_word.dart';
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

SettingsRepository fakeSettings({String? apiKey = 'secret-1234'}) =>
    SettingsRepository(
      preferences: FakePreferences(),
      keyStore: FakeKeyStore(apiKey),
      keyVerifier: FakeKeyVerifier(),
    );

class FakeWordRepository extends Fake implements WordRepository {
  FakeWordRepository([List<WordEntry> words = const []]) : words = [...words];

  final List<WordEntry> words;

  @override
  Future<List<WordEntry>> listNewestFirst() async => [...words];

  @override
  Future<WordEntry?> findById(String id) async =>
      words.where((word) => word.id == id).firstOrNull;

  @override
  Future<void> delete(String id) async =>
      words.removeWhere((word) => word.id == id);
}

class FakeAnalyzeWord extends Fake implements AnalyzeWord {
  FakeAnalyzeWord([FakeWordRepository? repository])
    : repository = repository ?? FakeWordRepository();

  final FakeWordRepository repository;
  final analyzedInputs = <String>[];
  Future<AnalysisResult> Function(String input)? onAnalyze;

  @override
  Future<AnalysisResult> call(String input) async {
    analyzedInputs.add(input);
    final result = await onAnalyze!(input);
    if (result is Analyzed) repository.words.insert(0, result.entry);
    return result;
  }
}
