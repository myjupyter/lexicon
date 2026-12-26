Map<String, dynamic> classifyResponse({
  String lemma = 'run',
  List<(String, String)> groups = const [('verb', '/rʌn/')],
}) => {
  'status': 'ok',
  'lemma': lemma,
  'groups': [
    for (final (partOfSpeech, transcription) in groups)
      {'partOfSpeech': partOfSpeech, 'transcription': transcription},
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
