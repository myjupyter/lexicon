import '../../models/details_spec.dart';
import '../../models/word_group.dart';
import 'response_json.dart';

class DetailsParser {
  const DetailsParser(this.spec);

  final DetailsSpec spec;

  GroupDetails parse(String responseText) {
    final json = decodeResponse(responseText);
    return GroupDetails(
      attributes: _parseAttributes(json['attributes']),
      forms: _parseForms(json['forms']),
    );
  }

  Map<String, String> _parseAttributes(Object? value) {
    if (spec.attributes.isEmpty) return const {};
    final json = asObject(value, 'attributes');
    return {
      for (final attribute in spec.attributes)
        attribute.key: _parseValue(json[attribute.key], attribute),
    };
  }

  String _parseValue(Object? value, AttributeSpec attribute) =>
      value is String && attribute.values.contains(value)
      ? value
      : throw FormatException('Unexpected value: ${attribute.key}');

  Map<String, String> _parseForms(Object? value) {
    final json = value == null
        ? const <String, dynamic>{}
        : asObject(value, 'forms');
    return {
      for (final form in spec.forms)
        form.key: ?_parseForm(json[form.key], form),
    };
  }

  String? _parseForm(Object? value, FormSpec form) => switch (value) {
    null => null,
    final String text => text.trim().isEmpty ? null : text.trim(),
    _ => throw FormatException('Expected text: ${form.key}'),
  };
}
