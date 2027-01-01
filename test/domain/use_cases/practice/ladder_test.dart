import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

import '../../../../testing/fakes.dart';
import '../../../../testing/sample_words.dart';

void main() {
  final now = DateTime(2026, 3, 10);
  final today = practiceDay(now);
  const senseId = 'word-0-sense';
  const wordId = 'word-0';
  const cardsOnly = LearningGoal(exercises: {ExerciseType.cards});

  late FakePracticeRepository repository;
  late Practice practice;

  setUp(() {
    repository = FakePracticeRepository(
      FakeWordRepository([SavedWord(word: numberedWord(0))]),
    );
    practice = fakePractice(repository, () => now);
  });

  void have(
    int score, {
    int fullStreak = 0,
    int confirmations = 0,
    bool learned = false,
    int dueIn = 0,
    int scoredDaysAgo = 40,
  }) => repository.progress[senseId] = SenseProgress(
    senseId: senseId,
    score: score,
    fullStreak: fullStreak,
    confirmations: confirmations,
    dueDay: today + dueIn,
    lastScoredDay: today - scoredDaysAgo,
    learnedAt: learned ? DateTime(2026) : null,
  );

  Future<List<String>> portion(
    ExerciseType exercise, [
    SessionKind kind = SessionKind.today,
  ]) => practice.compose(exercise, Language.en, kind);

  Future<(List<String>, List<String>)> portions() async =>
      (await portion(ExerciseType.cards), await portion(ExerciseType.gaps));

  test('a new sense is taken by every exercise', () async {
    final (cards, gaps) = await portions();

    expect(cards, [wordId]);
    expect(gaps, [wordId]);
  });

  test('a sense that passed Cards is left to Fill the gaps', () async {
    have(6);

    final (cards, gaps) = await portions();

    expect(cards, isEmpty);
    expect(gaps, [wordId]);
  });

  test('Cards keeps a sense until its extra repetitions are done', () async {
    repository.savedGoals[Language.en] = const LearningGoal(
      extraRepetitions: 1,
    );
    have(6);
    expect(await portion(ExerciseType.cards), [wordId]);

    have(6, confirmations: 1);
    expect(await portion(ExerciseType.cards), isEmpty);
  });

  test('the last chosen exercise takes a sense until learned', () async {
    repository.savedGoals[Language.en] = cardsOnly;
    have(6);

    expect(await portion(ExerciseType.cards), [wordId]);
  });

  test('Cards takes a fallen back sense again', () async {
    have(4);

    expect(await portion(ExerciseType.cards), [wordId]);
  });

  test('a learned sense is checked in any exercise', () async {
    repository.savedCheckLearnedDays = 30;
    have(8, fullStreak: 2, learned: true);

    final (cards, gaps) = await portions();

    expect(cards, [wordId]);
    expect(gaps, [wordId]);
  });

  test('a repeat picks its words at random', () async {
    final words = FakeWordRepository([
      for (var i = 0; i < 6; i++) SavedWord(word: numberedWord(i)),
    ]);
    final practised = FakePracticeRepository(words);
    for (var i = 0; i < 6; i++) {
      practised.progress['word-$i-sense'] = SenseProgress(
        senseId: 'word-$i-sense',
        score: i,
        fullStreak: 0,
        dueDay: today,
      );
    }
    practised.savedSettings[(
      ExerciseType.cards,
      Language.en,
    )] = const PracticeSettings(
      exercise: ExerciseType.cards,
      language: Language.en,
      batchSize: 2,
    );
    final repeating = fakePractice(practised, () => now);
    final seen = <String>{};

    for (var i = 0; i < 50; i++) {
      final picked = await repeating.compose(
        ExerciseType.cards,
        Language.en,
        SessionKind.repeat,
      );
      expect(picked.toSet(), hasLength(2));
      seen.addAll(picked);
    }

    expect(seen, hasLength(6));
  });

  test('a repeat takes a passed sense', () async {
    have(6, dueIn: 5);

    expect(await portion(ExerciseType.cards, SessionKind.repeat), [wordId]);
  });

  test('asks the sense the exercise takes', () async {
    final saved = twoSenseRun().word;
    final group = saved.groups.single;
    final word = saved.copyWith(
      groups: [
        group.withSenses([
          for (final sense in group.senses!)
            marked(
              sense,
              progress: sense == group.senses!.first
                  ? SenseProgress(
                      senseId: sense.id,
                      score: 6,
                      fullStreak: 1,
                      dueDay: today,
                    )
                  : null,
            ),
        ]),
      ],
    );

    Future<String> asked(ExerciseType exercise) async =>
        (await practice.senseOf(word, exercise, SessionKind.today))!.sense.id;

    expect(await asked(ExerciseType.cards), group.senses!.last.id);
    expect(await asked(ExerciseType.gaps), group.senses!.first.id);
  });

  test('a lowered goal waits for the extra repetitions', () async {
    const repeated = LearningGoal(extraRepetitions: 2);
    const repeatedCards = LearningGoal(
      exercises: {ExerciseType.cards},
      extraRepetitions: 2,
    );
    repository.savedGoals[Language.en] = repeated;
    have(6, fullStreak: 2, confirmations: 1);

    await practice.saveGoal(Language.en, repeatedCards);
    expect(repository.progress[senseId]!.isLearned, isFalse);

    repository.savedGoals[Language.en] = repeated;
    have(6, fullStreak: 2, confirmations: 2);

    await practice.saveGoal(Language.en, repeatedCards);
    expect(repository.progress[senseId]!.isLearned, isTrue);
  });

  test('a raised goal returns senses below it to learning', () async {
    repository.savedGoals[Language.en] = cardsOnly;
    have(6, fullStreak: 2, learned: true);

    expect(
      await practice.returningSenses(Language.en, const LearningGoal()),
      1,
    );
    await practice.saveGoal(Language.en, const LearningGoal());

    expect(repository.progress[senseId]!.isLearned, isFalse);
    expect(repository.savedGoals[Language.en], const LearningGoal());
  });

  test('an unmarked sense is relearned but not counted', () async {
    final word = twoSenseRun().word;
    final group = word.groups.single;
    final unmarked = group.senses!.first;
    final practised = FakePracticeRepository(
      FakeWordRepository([
        SavedWord(
          word: word.copyWith(
            groups: [
              group.withSenses([unmarked, marked(group.senses!.last)]),
            ],
          ),
        ),
      ]),
    );
    practised.savedGoals[Language.en] = cardsOnly;
    practised.progress[unmarked.id] = SenseProgress(
      senseId: unmarked.id,
      score: 6,
      fullStreak: 2,
      dueDay: today,
      learnedAt: DateTime(2026),
    );
    final raising = fakePractice(practised, () => now);

    expect(await raising.returningSenses(Language.en, const LearningGoal()), 0);
    await raising.saveGoal(Language.en, const LearningGoal());

    expect(practised.progress[unmarked.id]!.isLearned, isFalse);
  });

  test('a lowered goal learns senses that reach it', () async {
    have(6, fullStreak: 2);

    await practice.saveGoal(Language.en, cardsOnly);

    expect(repository.progress[senseId]!.learnedAt, now);
  });

  test('a changed number of repetitions keeps senses learned', () async {
    have(8, fullStreak: 2, learned: true);
    const more = LearningGoal(extraRepetitions: 3);

    expect(await practice.returningSenses(Language.en, more), 0);
    await practice.saveGoal(Language.en, more);

    expect(repository.progress[senseId]!.isLearned, isTrue);
  });

  Future<ExerciseStatus> status(ExerciseType exercise) =>
      practice.status(exercise, Language.en);

  Future<void> typed(ExerciseType exercise) => practice.answer(
    senseId,
    exercise: exercise,
    result: ReviewResult.typed,
    mode: PracticeMode.portion,
  );

  test('a word done in Cards can be done in Fill the gaps once', () async {
    await typed(ExerciseType.cards);
    expect(await portion(ExerciseType.cards), isEmpty);
    expect(await portion(ExerciseType.gaps), [wordId]);

    await typed(ExerciseType.gaps);

    expect(await portion(ExerciseType.gaps), isEmpty);
    expect(repository.progress[senseId]!.score, 2);
  });

  test('tells when the next words come', () async {
    await typed(ExerciseType.cards);

    expect((await status(ExerciseType.cards)).daysToNext, 2);
    expect((await status(ExerciseType.gaps)).daysToNext, isNull);
  });

  test('announces nothing for a sense that passed the exercise', () async {
    have(6, dueIn: 9);

    expect((await status(ExerciseType.cards)).daysToNext, isNull);
    expect((await status(ExerciseType.gaps)).daysToNext, 9);
  });

  group('with two senses', () {
    late FakePracticeRepository two;
    late List<String> ids;
    late String id;

    setUp(() {
      final saved = twoSenseRun().word;
      final group = saved.groups.single;
      final word = saved.copyWith(
        groups: [
          group.withSenses([for (final sense in group.senses!) marked(sense)]),
        ],
      );
      id = word.id;
      ids = [for (final sense in group.senses!) sense.id];
      two = FakePracticeRepository(FakeWordRepository([SavedWord(word: word)]));
    });

    void scoredToday(String senseId, ExerciseType exercise) {
      two.progress[senseId] = SenseProgress(
        senseId: senseId,
        score: 4,
        fullStreak: 1,
        dueDay: today - 9,
        dueDays: {exercise: today + 4, ExerciseType.gaps: today + 3},
        lastScoredDay: today,
      );
      two.events.add(
        ReviewEvent(
          senseId: senseId,
          exercise: exercise,
          createdAt: now,
          result: ReviewResult.typed,
          scoreBefore: 3,
          scoreAfter: 4,
          mode: PracticeMode.portion,
        ),
      );
    }

    Future<List<String>> gaps() => fakePractice(
      two,
      () => now,
    ).compose(ExerciseType.gaps, Language.en, SessionKind.today);

    test('a due sense is asked after another one in Cards', () async {
      scoredToday(ids.first, ExerciseType.cards);
      two.progress[ids.last] = SenseProgress(
        senseId: ids.last,
        score: 2,
        fullStreak: 1,
        dueDay: today - 1,
      );

      expect(await gaps(), [id]);
    });

    test('an exercise asks a word once a day', () async {
      scoredToday(ids.first, ExerciseType.gaps);
      two.progress[ids.last] = SenseProgress(
        senseId: ids.last,
        score: 2,
        fullStreak: 1,
        dueDay: today - 1,
      );

      expect(await gaps(), isEmpty);
    });
  });
}
