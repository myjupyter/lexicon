import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';

JsonSchema examplesSchema({required bool withTranslations}) => JsonSchema.array(
  minItems: 2,
  maxItems: 3,
  items: JsonSchema.object(
    required: ['sentence', if (withTranslations) 'translation'],
    properties: {
      'sentence': const JsonSchema.string(),
      if (withTranslations) 'translation': const JsonSchema.string(),
    },
  ),
);

List<Example> parseExamples(Object? value, {required bool withTranslations}) =>
    [
      for (final example in asList(value, 'examples', min: 2, max: 3))
        _parseExample(asObject(example, 'example'), withTranslations),
    ];

Example _parseExample(Map<String, dynamic> json, bool withTranslations) {
  final translation = json['translation'];
  if (!withTranslations && translation != null && translation != '') {
    throw const FormatException('Unexpected example translation');
  }
  return Example(
    sentence: asText(json['sentence'], 'sentence'),
    translation: withTranslations
        ? asText(translation, 'example translation')
        : null,
  );
}
