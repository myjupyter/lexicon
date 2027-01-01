import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Two spellings of the same word or name give the same key.
String lookupKey(String text) => unorm
    .nfc(text)
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ')
    .toLowerCase()
    .replaceAll('’', "'");
