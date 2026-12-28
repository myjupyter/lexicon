import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/auth/apple_client_config.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.text);

  final String text;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(text));
}

void main() {
  const id = 'GOOGLE_IOS_CLIENT_ID=1-a.apps.googleusercontent.com';
  const scheme = 'GOOGLE_IOS_REVERSED_CLIENT_ID=com.googleusercontent.apps.1-a';

  Future<bool> check(String text) => hasAppleClient(_Bundle(text), 'IOS');

  test('accepts a matching client ID and URL scheme', () async {
    expect(await check('$id\r\n$scheme\r\n'), isTrue);
  });

  test('rejects missing, empty or mismatched keys', () async {
    expect(await check(''), isFalse);
    expect(await check(id), isFalse);
    expect(await check(scheme), isFalse);
    expect(await check('GOOGLE_IOS_CLIENT_ID=\n$scheme'), isFalse);
    expect(await check('$id\n${scheme}b'), isFalse);
  });

  test('accepts the keys of this repository', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    expect(await hasAppleClient(rootBundle, 'IOS'), isTrue);
    expect(await hasAppleClient(rootBundle, 'MACOS'), isTrue);
  });
}
