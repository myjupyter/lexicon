import 'dart:convert';

String withoutNulls(String response) {
  try {
    return jsonEncode(_prune(jsonDecode(response)));
  } on FormatException {
    return response;
  }
}

Object? _prune(Object? value) => switch (value) {
  final Map<String, dynamic> map => {
    for (final MapEntry(:key, :value) in map.entries)
      if (value != null) key: _prune(value),
  },
  final List<dynamic> list => [
    for (final item in list)
      if (item != null) _prune(item),
  ],
  _ => value,
};
