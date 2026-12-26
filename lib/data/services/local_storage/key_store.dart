import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String apiKey);
  Future<void> delete();
}

class SecureKeyStore implements KeyStore {
  const SecureKeyStore(this._storage);

  static const _entryName = 'gemini_api_key';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _entryName);

  @override
  Future<void> write(String apiKey) =>
      _storage.write(key: _entryName, value: apiKey);

  @override
  Future<void> delete() => _storage.delete(key: _entryName);
}
