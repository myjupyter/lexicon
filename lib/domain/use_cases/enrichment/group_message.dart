import 'package:lexicon/domain/models/word_group.dart';

String groupMessage(String lemma, WordGroup group) => [
  'Word: $lemma',
  'Part of speech: ${group.partOfSpeech.code}',
  'Transcription: ${group.transcription}',
  if (group.gender case final gender?) 'Gender: ${gender.code}',
  if (group.hint case final hint?) 'Which word: $hint',
].join('\n');
