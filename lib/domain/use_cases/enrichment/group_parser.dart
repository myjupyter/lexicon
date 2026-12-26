import '../../models/word_entry.dart';
import '../../models/word_group.dart';
import 'group_prompt.dart';
import 'response_json.dart';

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
    examples: [
      for (final example in asList(
        json['examples'],
        'examples',
        min: 2,
        max: 3,
      ))
        _parseExample(asObject(example, 'example')),
    ],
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

  Example _parseExample(Map<String, dynamic> json) {
    final translation = json['translation'];
    if (!expectsTranslations && translation != null && translation != '') {
      throw const FormatException('Unexpected example translation');
    }
    return Example(
      sentence: asText(json['sentence'], 'sentence'),
      translation: expectsTranslations
          ? asText(translation, 'example translation')
          : null,
    );
  }
}
