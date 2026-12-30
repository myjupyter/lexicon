import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'gemini_api_key': 'old-key'});
  });

  test('reads a Gemini key saved by a Gemini-only version', () async {
    const store = SecureKeyStore(FlutterSecureStorage(), providerId: 'gemini');

    expect(await store.read(), 'old-key');
  });

  test('keeps the key of each provider apart', () async {
    const gemini = SecureKeyStore(FlutterSecureStorage(), providerId: 'gemini');
    const other = SecureKeyStore(FlutterSecureStorage(), providerId: 'openai');

    await other.write('new-key');
    await other.delete();

    expect(await other.read(), isNull);
    expect(await gemini.read(), 'old-key');
  });
}
