import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_check.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';

import '../../../../../testing/fakes.dart';
import '../../../../../testing/sample_words.dart';

void main() {
  late FakeWordRepository words;
  late FakePracticeRepository repository;
  late Reviews reviews;

  Future<ReviewOutcome> answer(
    SavedWord saved,
    GapAction action, {
    String answer = 'ran',
    String text = '',
    bool isTranslated = false,
  }) async {
    words = FakeWordRepository([saved]);
    repository = FakePracticeRepository(words);
    reviews = fakeReviews(words, repository);
    final runId = await reviews.open(saved.word.id, ExerciseType.gaps);
    return reviews.answer(
      runId,
      GapInput(
        action,
        mode: PracticeMode.portion,
        senseId: 'run-id-sense',
        answer: answer,
        text: text,
        isTranslated: isTranslated,
      ).encode(),
    );
  }

  Matcher scores(ReviewResult result) =>
      isA<ReviewScored>().having((s) => s.result, 'result', result);

  test('scores the typed form with 1', () async {
    expect(
      await answer(russianRun(), GapAction.typed, text: 'Ran'),
      scores(ReviewResult.typed),
    );
    expect(repository.events.single.exercise, ExerciseType.gaps);
    expect(repository.events.single.scoreAfter, 2);
  });

  test('scores an answer after the translation with 0.5', () async {
    expect(
      await answer(
        russianRun(),
        GapAction.typed,
        text: 'ran',
        isTranslated: true,
      ),
      scores(ReviewResult.hinted),
    );
  });

  test('keeps the word in another form unscored', () async {
    expect(
      await answer(russianRun(), GapAction.typed, text: 'run'),
      isA<ReviewRejected>(),
    );
    expect(repository.events, isEmpty);
  });

  test('accepts a French word without its accent with 0.5', () async {
    expect(
      await answer(
        frenchWord(),
        GapAction.typed,
        answer: 'école',
        text: 'ecole',
      ),
      scores(ReviewResult.accent),
    );
  });

  test('scores a right choice with 0.5', () async {
    expect(
      await answer(russianRun(), GapAction.chosen, text: 'ran'),
      scores(ReviewResult.chosen),
    );
  });

  test('scores a wrong choice with 0', () async {
    expect(
      await answer(russianRun(), GapAction.chosen, text: 'sat'),
      scores(ReviewResult.wrongChoice),
    );
  });

  test('scores a revealed answer with 0', () async {
    expect(
      await answer(russianRun(), GapAction.revealed),
      scores(ReviewResult.revealed),
    );
  });

  test('drops the answer for a deleted word', () async {
    words = FakeWordRepository([russianRun()]);
    repository = FakePracticeRepository(words);
    reviews = fakeReviews(words, repository);
    final runId = await reviews.open('run-id', ExerciseType.gaps);
    await words.delete('run-id');

    final outcome = await reviews.answer(
      runId,
      const GapInput(
        GapAction.revealed,
        mode: PracticeMode.portion,
        senseId: 'run-id-sense',
        answer: 'ran',
      ).encode(),
    );

    expect(outcome, isA<ReviewLost>());
    expect(repository.events, isEmpty);
  });
}
