import 'package:lexicon/data/key_store.dart';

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
