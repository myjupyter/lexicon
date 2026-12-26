import 'dart:convert';

Map<String, dynamic> decodeResponse(String responseText) =>
    asObject(jsonDecode(responseText), 'response');

Map<String, dynamic> asObject(Object? value, String name) =>
    value is Map<String, dynamic>
    ? value
    : throw FormatException('Expected an object: $name');

String asText(Object? value, String name) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  throw FormatException('Missing text: $name');
}

List<dynamic> asList(Object? value, String name, {int min = 1, int? max}) {
  if (value is List &&
      value.length >= min &&
      (max == null || value.length <= max)) {
    return value;
  }
  throw FormatException('Unexpected number of items: $name');
}
