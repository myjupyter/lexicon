import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';

WordSense identified(WordSense sense, String id) => WordSense(
  id: id,
  translations: sense.translations,
  meaning: sense.meaning,
  grammar: sense.grammar,
  examples: sense.examples,
  isLearning: sense.isLearning,
  progress: sense.progress,
);

WordSense learning(WordSense sense) => WordSense(
  id: sense.id,
  translations: sense.translations,
  meaning: sense.meaning,
  grammar: sense.grammar,
  examples: sense.examples,
  isLearning: true,
);

const runSense = WordSense(
  id: 'run-sense',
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
);

SavedWord russianRun({
  String id = 'run-id',
  String enteredWord = 'ran',
  PipelineRun? run,
}) => SavedWord(
  word: Word(
    id: id,
    enteredWord: enteredWord,
    lemma: 'run',
    studiedLanguage: Language.en,
    nativeLanguage: Language.ru,
    groups: [
      WordGroup(
        partOfSpeech: PartOfSpeech.verb,
        transcription: '/rʌn/',
        senses: [identified(runSense, '$id-sense')],
      ),
    ],
    modelId: 'test-model',
    createdAt: DateTime(2026, 1, 1),
  ),
  run: run,
);

const manageSense = WordSense(
  id: 'manage-sense',
  translations: ['управлять'],
  meaning: 'Руководить работой.',
  grammar: 'run a business',
  examples: [
    Example(
      sentence: 'They run a small shop.',
      translation: 'Они держат маленький магазин.',
    ),
  ],
);

const joggingSense = WordSense(
  id: 'jogging-sense',
  translations: ['пробежка'],
  meaning: 'Бег ради здоровья.',
  grammar: '',
  examples: [Example(sentence: 'I went for a run.')],
);

SavedWord twoSenseRun() => SavedWord(
  word: russianRun().word.copyWith(
    groups: const [
      WordGroup(
        partOfSpeech: PartOfSpeech.verb,
        transcription: '/rʌn/',
        senses: [runSense, manageSense],
      ),
    ],
  ),
);

SavedWord verbAndNounRun({PipelineRun? run}) => SavedWord(
  word: russianRun().word.copyWith(
    groups: const [
      WordGroup(
        partOfSpeech: PartOfSpeech.verb,
        transcription: '/rʌn/',
        senses: [runSense, manageSense],
      ),
      WordGroup(
        partOfSpeech: PartOfSpeech.noun,
        transcription: '/rʌn/',
        senses: [joggingSense],
      ),
    ],
  ),
  run: run,
);

SavedWord englishReceive() => SavedWord(
  word: Word(
    id: 'receive-id',
    enteredWord: 'receive',
    lemma: 'receive',
    studiedLanguage: Language.en,
    nativeLanguage: Language.en,
    groups: const [
      WordGroup(
        partOfSpeech: PartOfSpeech.verb,
        transcription: '/rɪˈsiːv/',
        senses: [
          WordSense(
            id: 'receive-sense',
            meaning: 'To get something that someone gives you.',
            grammar: '',
            examples: [
              Example(sentence: 'I received a letter.'),
              Example(sentence: 'Did you receive my email?'),
            ],
          ),
        ],
      ),
    ],
    modelId: 'test-model',
    createdAt: DateTime(2026, 1, 2),
  ),
);

PipelineRun runState(
  PipelineStatus status, {
  String wordId = 'run-id',
  StepError? error,
  String? suggestion,
}) => PipelineRun(
  id: 'pipeline-$wordId',
  subject: Subject(wordSubjectType, wordId),
  type: 'enrich',
  status: status,
  error: error,
  suggestion: suggestion,
  createdAt: DateTime(2026),
);

SavedWord unfilledWord(
  PipelineRun run, {
  String id = 'run-id',
  String enteredWord = 'recieve',
}) => SavedWord(
  word: Word(
    id: id,
    enteredWord: enteredWord,
    studiedLanguage: Language.en,
    nativeLanguage: Language.ru,
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
  run: run,
);

SavedWord partlyFilledRecord(PipelineRun run) => SavedWord(
  word: Word(
    id: 'run-id',
    enteredWord: 'record',
    lemma: 'record',
    studiedLanguage: Language.en,
    nativeLanguage: Language.ru,
    groups: const [
      WordGroup(
        partOfSpeech: PartOfSpeech.noun,
        transcription: '/ˈrɛkərd/',
        senses: [runSense],
      ),
      WordGroup(partOfSpeech: PartOfSpeech.verb, transcription: '/rɪˈkɔrd/'),
    ],
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
  run: run,
);

SavedWord frenchWord({PipelineRun? run}) => SavedWord(
  word: Word(
    id: 'run-id',
    enteredWord: 'école',
    lemma: 'école',
    studiedLanguage: Language.fr,
    nativeLanguage: Language.ru,
    groups: const [
      WordGroup(
        partOfSpeech: PartOfSpeech.noun,
        transcription: '/e.kɔl/',
        senses: [runSense],
      ),
    ],
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
  run: run,
);

const towerVariant = WordVariant(
  lemma: 'tour',
  hint: 'башня',
  groups: [
    WordGroup(
      partOfSpeech: PartOfSpeech.noun,
      transcription: '/tuʁ/',
      gender: Gender.feminine,
    ),
  ],
);

const turnVariant = WordVariant(
  lemma: 'tour',
  hint: 'поворот',
  groups: [
    WordGroup(
      partOfSpeech: PartOfSpeech.noun,
      transcription: '/tuʁ/',
      gender: Gender.masculine,
    ),
  ],
);

SavedWord ambiguousTour() => SavedWord(
  word: Word(
    id: 'run-id',
    enteredWord: 'tour',
    studiedLanguage: Language.fr,
    nativeLanguage: Language.ru,
    variants: const [turnVariant, towerVariant],
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
  run: runState(PipelineStatus.needsInput, error: StepError.ambiguous),
);

const verbDetails = GroupDetails(
  attributes: {'type': 'irregular', 'transitivity': 'both'},
  forms: {
    'past': WordForm(
      text: 'ran',
      transcription: '/ræn/',
      examples: [
        Example(sentence: 'He ran home.', translation: 'Он побежал домой.'),
      ],
    ),
    'past_participle': WordForm(text: 'run'),
  },
);

const nounDetails = GroupDetails(
  attributes: {'countability': 'countable'},
  forms: {'plural': WordForm(text: 'runs')},
);

SavedWord detailedRun({
  GroupDetails? verb = verbDetails,
  GroupDetails? noun = nounDetails,
  PipelineRun? run,
}) {
  final saved = verbAndNounRun(run: run);
  final [verbGroup, nounGroup] = saved.word.groups;
  WordGroup detailed(WordGroup group, GroupDetails? details) => details == null
      ? group.awaitingDetails()
      : group.awaitingDetails().withDetails(details);
  return SavedWord(
    word: saved.word.copyWith(
      groups: [detailed(verbGroup, verb), detailed(nounGroup, noun)],
    ),
    run: run,
  );
}

Word numberedWord(int number) => Word(
  id: 'word-$number',
  enteredWord: 'word$number',
  lemma: 'word$number',
  studiedLanguage: Language.en,
  nativeLanguage: Language.ru,
  groups: [
    WordGroup(
      partOfSpeech: PartOfSpeech.verb,
      transcription: '/wɜːd/',
      senses: [identified(runSense, 'word-$number-sense')],
    ),
  ],
  modelId: 'test-model',
  createdAt: DateTime(2026, 1, 1, 0, number),
);
