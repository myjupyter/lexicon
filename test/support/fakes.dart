import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/key_store.dart';
import 'package:lexicon/domain/language_model.dart';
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
