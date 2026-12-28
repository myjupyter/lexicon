import 'package:flutter/services.dart';

/// Whether `config/app.env` holds a matching client ID and URL scheme for
/// [platform], `IOS` or `MACOS`. Without them the native SDK closes the app.
Future<bool> hasAppleClient(AssetBundle bundle, String platform) async {
  final entries = {
    for (final line in (await bundle.loadString('config/app.env')).split('\n'))
      if (line.split('=') case [final key, final value])
        key.trim(): value.trim(),
  };
  final id = entries['GOOGLE_${platform}_CLIENT_ID'] ?? '';
  final scheme = entries['GOOGLE_${platform}_REVERSED_CLIENT_ID'] ?? '';
  return id.isNotEmpty && scheme == id.split('.').reversed.join('.');
}
