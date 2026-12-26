import 'package:lexicon/domain/models/json_schema.dart';

typedef GroupSpec = (String, String);

Map<String, dynamic> variantResponse({
  String lemma = 'run',
  String hint = 'бежать',
  String? gender,
  List<GroupSpec> groups = const [('verb', '/rʌn/')],
}) => {
  'lemma': lemma,
  'hint': hint,
  'groups': [
    for (final (partOfSpeech, transcription) in groups)
      {
        'partOfSpeech': partOfSpeech,
        'transcription': transcription,
        'gender': ?gender,
      },
  ],
};

Map<String, dynamic> variantsResponse(List<Map<String, dynamic>> variants) => {
  'status': 'ok',
  'variants': variants,
};

Map<String, dynamic> classifyResponse({
  String lemma = 'run',
  List<GroupSpec> groups = const [('verb', '/rʌn/')],
}) => variantsResponse([variantResponse(lemma: lemma, groups: groups)]);

Map<String, dynamic> detailsResponse(
  JsonSchema schema, {
  Map<String, String> forms = const {},
}) => {
  if (schema.properties!['attributes'] case final attributes?)
    'attributes': {
      for (final MapEntry(:key, :value) in attributes.properties!.entries)
        key: value.enumValues!.first,
    },
  'forms': {
    for (final MapEntry(:key, :value) in forms.entries)
      if (schema.properties!['forms']!.properties![key] case final form?)
        key: formResponse(
          value,
          withTranslations: form.properties!['examples']!.items!.required
              .contains('translation'),
        ),
  },
};

Map<String, dynamic> formResponse(
  String text, {
  bool withTranslations = true,
}) => {
  'text': text,
  'transcription': '/$text/',
  'examples': [
    for (var example = 0; example < 2; example++)
      {
        'sentence': 'Example with $text.',
        if (withTranslations) 'translation': 'Пример.',
      },
  ],
};

Map<String, dynamic> groupResponse({
  bool withTranslations = true,
  int senseCount = 1,
  int exampleCount = 2,
}) => {
  'senses': [
    for (var index = 0; index < senseCount; index++)
      <String, dynamic>{
        if (withTranslations) 'translations': ['бежать'],
        'meaning': 'Значение ${index + 1}.',
        'grammar': '',
        'examples': [
          for (var example = 0; example < exampleCount; example++)
            {
              'sentence': 'I run every day.',
              if (withTranslations) 'translation': 'Я бегаю каждый день.',
            },
        ],
      },
  ],
};

Map<String, dynamic> conjugationResponse(
  JsonSchema schema, {
  Set<String>? only,
}) => {
  for (final MapEntry(key: tense, value: table) in schema.properties!.entries)
    tense: <String, dynamic>{
      for (final person in table.properties!.keys)
        person: only == null || only.contains(person)
            ? {'text': '$person $tense', 'transcription': '/$person/'}
            : {'text': '', 'transcription': ''},
    },
};
