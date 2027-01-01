import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/practice/answer_check.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_question.dart';
import 'package:lexicon/domain/use_cases/practice/sense_selection.dart';

import '../../../../../testing/sample_words.dart';

void main() {
  test('asks by the translations of the first sense', () {
    final question = cardQuestion(
      twoSenseRun().word,
      sensesOf(twoSenseRun().word).first,
    );

    expect(question.prompt, 'бежать, бегать');
    expect(question.answer, 'run');
  });

  test('asks by the given sense', () {
    final word = twoSenseRun().word;

    final question = cardQuestion(word, senseById(word, manageSense.id)!);

    expect(question.prompt, 'управлять');
    expect(question.senseId, manageSense.id);
  });

  test('shows the meaning with the word hidden without translations', () {
    final word = Word(
      id: 'id',
      enteredWord: 'ran',
      lemma: 'run',
      studiedLanguage: Language.en,
      nativeLanguage: Language.en,
      groups: const [
        WordGroup(
          partOfSpeech: PartOfSpeech.verb,
          transcription: '/rʌn/',
          senses: [
            WordSense(
              meaning: 'Run: she ran, never a runner.',
              grammar: '',
              examples: [],
            ),
          ],
        ),
      ],
      modelId: 'test-model',
      createdAt: DateTime(2026),
    );

    final question = cardQuestion(word, sensesOf(word).single);

    expect(question.prompt, '…: she …, never a runner.');
  });

  AnswerCheck french(String input, String answer) =>
      checkAnswer(input, answer: answer, language: Language.fr);

  test('ignores case, outer spaces and apostrophe style', () {
    expect(french("  Aujourd’HUI ", "aujourd'hui"), AnswerCheck.correct);
  });

  test('accepts a French answer with a leading article', () {
    expect(french('la maison', 'maison'), AnswerCheck.correct);
    expect(french('l’école', 'école'), AnswerCheck.correct);
    expect(french('la plupart', 'la plupart'), AnswerCheck.correct);
  });

  test('accepts missing accents in French only', () {
    expect(french('ecole', 'école'), AnswerCheck.accentOnly);
    expect(french("l'ecole", 'école'), AnswerCheck.accentOnly);
    expect(
      checkAnswer('cafe', answer: 'café', language: Language.en),
      AnswerCheck.wrong,
    );
  });

  test('rejects another word and keeps English articles', () {
    expect(french('maisons', 'maison'), AnswerCheck.wrong);
    expect(
      checkAnswer('the run', answer: 'run', language: Language.en),
      AnswerCheck.wrong,
    );
  });
}
