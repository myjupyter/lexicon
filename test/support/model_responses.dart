import 'dart:convert';

Map<String, dynamic> okResponse({
  String lemma = 'run',
  bool withTranslations = true,
  int exampleCount = 2,
}) => {
  'status': 'ok',
  'lemma': lemma,
  'transcription': '/rʌn/',
  'senses': [
    <String, dynamic>{
      'partOfSpeech': 'verb',
      if (withTranslations) 'translations': ['бежать'],
      'meaning': 'Быстро двигаться на ногах.',
      'grammar': '',
      'examples': [
        for (var index = 0; index < exampleCount; index++)
          {
            'sentence': 'I run every day.',
            if (withTranslations) 'translation': 'Я бегаю каждый день.',
          },
      ],
    },
  ],
};

String okResponseText({String lemma = 'run'}) =>
    jsonEncode(okResponse(lemma: lemma));
