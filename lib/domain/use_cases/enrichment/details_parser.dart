import 'package:lexicon/domain/models/details_spec.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/examples.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';

class DetailsParser {
  const DetailsParser(this.spec, {required this.expectsTranslations});

  final DetailsSpec spec;
  final bool expectsTranslations;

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

  Map<String, WordForm> _parseForms(Object? value) {
    final json = value == null
        ? const <String, dynamic>{}
        : asObject(value, 'forms');
    return {
      for (final form in spec.forms)
        form.key: ?_parseForm(json[form.key], form),
    };
  }

  WordForm? _parseForm(Object? value, FormSpec form) {
    if (value == null) return null;
    final json = asObject(value, form.key);
    final text = json['text'];
    if (text == null || text is String && text.trim().isEmpty) return null;
    return WordForm(
      text: asText(text, form.key),
      transcription: asText(json['transcription'], 'transcription'),
      examples: parseExamples(
        json['examples'],
        withTranslations: expectsTranslations,
      ),
    );
  }
}
