import 'dart:convert';

import '../domain/analysis_result.dart';
import '../domain/part_of_speech.dart';
import '../domain/word_entry.dart';

typedef WordEntryBuilder = WordEntry Function({
  required String lemma,
  required String transcription,
  required List<Sense> senses,
});

class WordResponseParser {
  const WordResponseParser({
    required this.expectsTranslations,
    required this.buildEntry,
  });

  final bool expectsTranslations;
  final WordEntryBuilder buildEntry;

  AnalysisResult parse(String responseText) {
    final json = _object(jsonDecode(responseText), 'response');
    return switch (json['status']) {
      'ok' => Analyzed(
        buildEntry(
          lemma: _text(json['lemma'], 'lemma'),
          transcription: _text(json['transcription'], 'transcription'),
          senses: [
            for (final sense in _list(json['senses'], 'senses', min: 1, max: 5))
              _parseSense(_object(sense, 'sense')),
          ],
        ),
      ),
      'misspelled' => Misspelled(_text(json['suggestion'], 'suggestion')),
      'wrong_language' => const WrongLanguage(),
      'not_a_word' => const NotAWord(),
      final status => throw FormatException('Unknown status', status),
    };
  }

  Sense _parseSense(Map<String, dynamic> json) => Sense(
    partOfSpeech: PartOfSpeech.fromCode(
      _text(json['partOfSpeech'], 'partOfSpeech'),
    ),
    translations: _parseTranslations(json['translations']),
    meaning: _text(json['meaning'], 'meaning'),
    grammar: _parseGrammar(json['grammar']),
    examples: [
      for (final example in _list(json['examples'], 'examples', min: 2, max: 3))
        _parseExample(_object(example, 'example')),
    ],
  );

  List<String> _parseTranslations(Object? value) {
    if (expectsTranslations) {
      return [
        for (final translation in _list(value, 'translations', min: 1, max: 3))
          _text(translation, 'translation'),
      ];
    }
    if (value != null) _list(value, 'translations', min: 0, max: 0);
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
      sentence: _text(json['sentence'], 'sentence'),
      translation: expectsTranslations
          ? _text(translation, 'example translation')
          : null,
    );
  }

  Map<String, dynamic> _object(Object? value, String name) =>
      value is Map<String, dynamic>
      ? value
      : throw FormatException('Expected an object: $name');

  String _text(Object? value, String name) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw FormatException('Missing text: $name');
  }

  List<dynamic> _list(
    Object? value,
    String name, {
    required int min,
    required int max,
  }) {
    if (value is List && value.length >= min && value.length <= max) {
      return value;
    }
    throw FormatException('Expected $min to $max items: $name');
  }
}
