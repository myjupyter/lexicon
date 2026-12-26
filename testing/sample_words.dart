import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_entry.dart';

WordEntry russianRun({
  String id = 'run-id',
  String enteredWord = 'ran',
  String lemma = 'run',
  DateTime? createdAt,
}) => WordEntry(
  id: id,
  enteredWord: enteredWord,
  lemma: lemma,
  transcription: '/rʌn/',
  studiedLanguage: Language.en,
  nativeLanguage: Language.ru,
  senses: const [
    Sense(
      partOfSpeech: PartOfSpeech.verb,
      translations: ['бежать', 'бегать'],
      meaning: 'Быстро двигаться на ногах.',
      grammar: 'run – ran – run',
      examples: [
        Example(
          sentence: 'I run every morning.',
          translation: 'Я бегаю каждое утро.',
        ),
        Example(
          sentence: 'She ran to the bus.',
          translation: 'Она побежала к автобусу.',
        ),
      ],
    ),
  ],
  modelId: 'test-model',
  createdAt: createdAt ?? DateTime(2026, 1, 1),
);

WordEntry englishReceive({String id = 'receive-id', DateTime? createdAt}) =>
    WordEntry(
      id: id,
      enteredWord: 'receive',
      lemma: 'receive',
      transcription: '/rɪˈsiːv/',
      studiedLanguage: Language.en,
      nativeLanguage: Language.en,
      senses: const [
        Sense(
          partOfSpeech: PartOfSpeech.verb,
          meaning: 'To get something that someone gives you.',
          grammar: '',
          examples: [
            Example(sentence: 'I received a letter.'),
            Example(sentence: 'Did you receive my email?'),
          ],
        ),
      ],
      modelId: 'test-model',
      createdAt: createdAt ?? DateTime(2026, 1, 2),
    );
