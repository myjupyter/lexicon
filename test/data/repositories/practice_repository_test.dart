import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';

import '../../../testing/sample_words.dart';

void main() {
  late AppDatabase database;
  late PracticeRepository practice;
  late WordRepository words;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    practice = PracticeRepository(database);
    words = WordRepository(database);
    addTearDown(database.close);
  });

  final now = DateTime(2026, 3, 10, 20);

  Future<void> answer(
    String wordId, {
    PracticeMode mode = PracticeMode.portion,
    bool isCheck = false,
  }) => practice.update(
    wordId,
    ExerciseType.cards,
    (_) => (
      progress: WordProgress(
        wordId: wordId,
        exercise: ExerciseType.cards,
        halfPoints: 2,
        fullStreak: 1,
        dueDay: practiceDay(now) + 2,
        lastScoredDay: practiceDay(now),
      ),
      event: ReviewEvent(
        wordId: wordId,
        exercise: ExerciseType.cards,
        createdAt: now,
        result: ReviewResult.typed,
        halfPointsBefore: 0,
        halfPointsAfter: 2,
        mode: mode,
        isCheck: isCheck,
      ),
    ),
  );

  test('a schedule has defaults until it is saved', () async {
    final schedule = await practice.schedule(ExerciseType.cards, Language.fr);

    expect(schedule.weekdays, PracticeSchedule.everyDay);
    expect(schedule.batchSize, 10);
    expect(schedule.checkLearnedDays, isNull);
    expect(schedule.reminderEnabled, isFalse);
  });

  test('keeps a schedule per language', () async {
    const french = PracticeSchedule(
      exercise: ExerciseType.cards,
      language: Language.fr,
      weekdays: {1, 5},
      batchSize: 20,
      checkLearnedDays: 30,
    );

    await practice.saveSchedule(french);

    expect(await practice.schedule(ExerciseType.cards, Language.fr), french);
    final english = await practice.schedule(ExerciseType.cards, Language.en);
    expect(english.batchSize, 10);
    expect(await practice.savedSchedules(), [french]);
  });

  test('stores progress and history, and offers finished words', () async {
    final word = englishReceive().word;
    await words.insertWord(word);

    await answer(word.id);

    final candidate = (await practice.candidates(
      ExerciseType.cards,
      Language.en,
    )).single;
    expect(candidate.progress?.halfPoints, 2);
    expect(await practice.history(word.id), hasLength(1));
    expect(await practice.watchIsPractised(word.id).first, isTrue);
  });

  test('counts distinct words answered in the portion of a day', () async {
    final word = englishReceive().word;
    await words.insertWord(word);

    await answer(word.id, isCheck: true);
    await answer(word.id);
    await answer(word.id, mode: PracticeMode.extra);

    Future<AnsweredCounts> countedOn(int day) => practice.answeredInPortion(
      ExerciseType.cards,
      Language.en,
      from: DateTime(2026, 3, day),
      to: DateTime(2026, 3, day + 1),
    );

    expect(await countedOn(10), const AnsweredCounts(words: 1, checks: 1));
    expect(await countedOn(11), const AnsweredCounts());
  });

  test('deleting a word deletes its progress and history', () async {
    final word = englishReceive().word;
    await words.insertWord(word);
    await answer(word.id);

    await words.delete(word.id);

    expect(await practice.progressOf(word.id, ExerciseType.cards), isNull);
    expect(await practice.history(word.id), isEmpty);
  });

  test('ignores an answer for a deleted word', () async {
    await answer('gone');

    expect(await practice.history('gone'), isEmpty);
  });
}
