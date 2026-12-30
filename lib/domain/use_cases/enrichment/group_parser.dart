import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/examples.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';

class GroupParser {
  const GroupParser({required this.expectsTranslations});

  final bool expectsTranslations;

  List<WordSense> parse(String responseText) => [
    for (final sense in asList(
      decodeResponse(responseText)['senses'],
      'senses',
    ).take(GroupPrompt.maxSenses))
      _parseSense(asObject(sense, 'sense')),
  ];

  WordSense _parseSense(Map<String, dynamic> json) => WordSense(
    translations: _parseTranslations(json['translations']),
    meaning: asText(json['meaning'], 'meaning'),
    grammar: _parseGrammar(json['grammar']),
    examples: parseExamples(
      json['examples'],
      withTranslations: expectsTranslations,
    ),
  );

  List<String> _parseTranslations(Object? value) {
    if (expectsTranslations) {
      return [
        for (final translation in asList(value, 'translations', max: 3))
          asText(translation, 'translation'),
      ];
    }
    if (value != null) asList(value, 'translations', min: 0, max: 0);
    return const [];
  }

  String _parseGrammar(Object? value) => value is String
      ? value.trim()
      : throw const FormatException('Missing grammar');
}
