import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/portion.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

import '../../../../testing/sample_words.dart';

void main() {
  const today = 1000;

  PracticeCandidate fresh(String id, {int age = 0}) =>
      PracticeCandidate(wordId: id, createdAt: DateTime(2026, 1, 100 - age));

  PracticeCandidate due(String id, {int overdue = 0, bool learned = false}) =>
      PracticeCandidate(
        wordId: id,
        createdAt: DateTime(2026),
        progress: WordProgress(
          wordId: id,
          exercise: ExerciseType.cards,
          halfPoints: learned ? 10 : 2,
          fullStreak: learned ? 2 : 0,
          dueDay: today - overdue,
          lastScoredDay: today - 40 - overdue,
          learnedAt: learned ? DateTime(2026) : null,
        ),
      );

  List<String> compose(
    List<PracticeCandidate> candidates, {
    int size = 10,
    int? checkDays = 30,
    AnsweredCounts answered = const AnsweredCounts(),
  }) => composePortion(
    candidates,
    size: size,
    today: today,
    checkLearnedDays: checkDays,
    answered: answered,
  );

  test('a backlog yields the most overdue words', () {
    final portion = compose([
      for (var i = 0; i < 100; i++) due('$i', overdue: i),
    ]);

    expect(portion, [for (var i = 99; i > 89; i--) '$i']);
  });

  test('takes due words, then the oldest new words, then checks', () {
    final portion = compose([
      due('check', learned: true),
      fresh('newer', age: 1),
      fresh('older', age: 2),
      due('learning'),
      due('tomorrow', overdue: -1),
    ]);

    expect(portion, ['learning', 'older', 'newer', 'check']);
  });

  test('checks take at most 30 percent, but at least one', () {
    final checks = [for (var i = 0; i < 50; i++) due('$i', learned: true)];

    expect(compose(checks), hasLength(3));
    expect(compose(checks, size: 2), hasLength(1));
    expect(compose(checks, checkDays: null), isEmpty);
  });

  test('checks do not crowd out words being learned', () {
    final portion = compose([
      for (var i = 0; i < 50; i++) due('check$i', learned: true),
      for (var i = 0; i < 10; i++) due('learning$i'),
    ]);

    expect(portion.where((id) => id.startsWith('check')), isEmpty);
  });

  test('answered words and checks count toward a resumed portion', () {
    final checks = [for (var i = 0; i < 50; i++) due('$i', learned: true)];

    expect(
      compose(checks, answered: const AnsweredCounts(words: 2, checks: 2)),
      hasLength(1),
    );
    expect(
      compose(checks, answered: const AnsweredCounts(words: 3, checks: 3)),
      isEmpty,
    );
  });

  test('only a first score of 0 gets a second look', () {
    expect(
      needsSecondLook(ReviewResult.revealed, PracticeMode.portion),
      isTrue,
    );
    expect(needsSecondLook(ReviewResult.hinted, PracticeMode.extra), isFalse);
    expect(
      needsSecondLook(ReviewResult.revealed, PracticeMode.secondLook),
      isFalse,
    );
  });

  group('Practice', () {
    late Practice practice;
    late PracticeRepository repository;
    var now = DateTime(2026, 3, 10, 20);

    setUp(() async {
      now = DateTime(2026, 3, 10, 20);
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      repository = PracticeRepository(database);
      practice = Practice(repository: repository, now: () => now);
      final words = WordRepository(database);
      for (var i = 0; i < 25; i++) {
        await words.insertWord(numberedWord(i));
      }
    });

    Future<List<String>> compose(SessionKind kind) =>
        practice.compose(ExerciseType.cards, Language.en, kind);

    Future<void> answer(
      String id, {
      ReviewResult result = ReviewResult.typed,
      PracticeMode mode = PracticeMode.portion,
    }) => practice.answer(
      id,
      exercise: ExerciseType.cards,
      result: result,
      mode: mode,
    );

    test('an interrupted portion continues with the rest', () async {
      for (final id in (await compose(SessionKind.today)).take(4)) {
        await answer(id);
      }

      final status = await practice.status(ExerciseType.cards, Language.en);
      expect((status.answered, status.size), (4, 10));
      expect(await compose(SessionKind.today), hasLength(6));
    });

    test('plans nothing on other days but offers extra practice', () async {
      await repository.saveSchedule(
        const PracticeSchedule(
          exercise: ExerciseType.cards,
          language: Language.en,
          weekdays: {DateTime.monday},
        ),
      );

      expect(await compose(SessionKind.today), isEmpty);
      expect(await compose(SessionKind.extra), hasLength(10));
    });

    test('an extra portion adds to a finished one', () async {
      final first = await compose(SessionKind.today);
      for (final id in first) {
        await answer(id);
      }

      expect(await compose(SessionKind.today), isEmpty);
      final extra = await compose(SessionKind.extra);
      expect(extra, hasLength(10));
      expect(extra.toSet().intersection(first.toSet()), isEmpty);
    });

    test('cramming changes neither points nor the next day', () async {
      final id = (await compose(SessionKind.today)).first;
      await answer(id);
      final before = await repository.progressOf(id, ExerciseType.cards);

      for (var i = 0; i < 5; i++) {
        expect(await compose(SessionKind.repeat), [id]);
        await answer(id, mode: PracticeMode.repeat);
      }

      expect(await repository.progressOf(id, ExerciseType.cards), before);
    });

    test('a forgotten word is back in the next portion', () async {
      final id = (await compose(SessionKind.today)).first;
      await answer(id);

      await practice.forget(id);

      expect((await compose(SessionKind.today)).first, id);
      expect((await repository.history(id)).last.result.scoreHalves, 0);
    });
  });
}
