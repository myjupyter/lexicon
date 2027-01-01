import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  late AppDatabase database;
  late PracticeRepository practice;
  late WordRepository words;
  late FakePreferences preferences;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    preferences = FakePreferences();
    practice = PracticeRepository(database, preferences);
    words = WordRepository(database);
    addTearDown(database.close);
  });

  final now = DateTime(2026, 3, 10, 20);

  Future<void> answer(
    String senseId, {
    PracticeMode mode = PracticeMode.portion,
    bool isCheck = false,
  }) => practice.update(
    senseId,
    (_) => (
      progress: SenseProgress(
        senseId: senseId,
        score: 2,
        fullStreak: 1,
        dueDay: practiceDay(now) + 2,
        dueDays: {ExerciseType.cards: practiceDay(now) + 2},
        lastScoredDay: practiceDay(now),
      ),
      event: ReviewEvent(
        senseId: senseId,
        exercise: ExerciseType.cards,
        createdAt: now,
        result: ReviewResult.typed,
        scoreBefore: 0,
        scoreAfter: 2,
        mode: mode,
        isCheck: isCheck,
      ),
    ),
  );

  test('settings have defaults until they are saved', () async {
    final settings = await practice.settings(ExerciseType.cards, Language.fr);

    expect(settings.batchSize, 10);
    expect(await practice.checkLearnedDays(), isNull);
  });

  test('keeps settings per language', () async {
    const french = PracticeSettings(
      exercise: ExerciseType.cards,
      language: Language.fr,
      batchSize: 20,
    );

    await practice.saveSettings(french);

    expect(await practice.settings(ExerciseType.cards, Language.fr), french);
    final english = await practice.settings(ExerciseType.cards, Language.en);
    expect(english.batchSize, 10);
  });

  test('keeps the learning goal per language', () async {
    const french = LearningGoal(
      exercises: {ExerciseType.cards},
      extraRepetitions: 2,
    );

    await practice.saveGoal(Language.fr, french);

    expect(await practice.goal(Language.fr), french);
    expect(await practice.goal(Language.en), const LearningGoal());
  });

  Future<void> earlierCheck(Language language, int? days) => database
      .into(database.practiceSchedules)
      .insert(
        PracticeScheduleRow(
          exerciseType: ExerciseType.cards.name,
          studiedLang: language.code,
          weekdays: 127,
          batchSize: 10,
          reminderEnabled: false,
          reminderFromMinutes: 600,
          reminderToMinutes: 720,
          reminderCount: 1,
          checkLearnedDays: days,
        ),
      );

  test('carries over the shortest earlier control check once', () async {
    await earlierCheck(Language.en, 60);
    await earlierCheck(Language.fr, 30);

    expect(await practice.checkLearnedDays(), 30);

    await practice.saveCheckLearnedDays(null);
    expect(await practice.checkLearnedDays(), isNull);
  });

  test('announces a changed control check', () async {
    final changes = StreamIterator(practice.watchChanges());
    addTearDown(changes.cancel);
    await changes.moveNext();

    await practice.saveCheckLearnedDays(14);

    expect(await changes.moveNext(), isTrue);
    expect(await practice.checkLearnedDays(), 14);
  });

  test('stores progress and history, and offers marked senses', () async {
    final word = englishReceive().word;
    final senseId = await insertMarked(words, word);

    await answer(senseId);

    final candidate = (await practice.words(Language.en)).single;
    expect(candidate.wordId, word.id);
    expect(candidate.marked.single.progress?.score, 2);
    expect(candidate.marked.single.progress?.dueDays, {
      ExerciseType.cards: practiceDay(now) + 2,
    });
    expect(await practice.history(word.id), hasLength(1));
    expect(await practice.watchIsPractised(word.id).first, isTrue);
  });

  test('saves which senses are learned', () async {
    final word = englishReceive().word;
    final senseId = await insertMarked(words, word);
    await answer(senseId);
    final before = (await practice.practised(Language.en)).single;

    await practice.saveLearned([before.progress.learnedSince(now)], now: now);

    final after = (await practice.practised(Language.en)).single;
    expect(after.progress.learnedAt, now);
    expect(await practice.languageOf(senseId), Language.en);
    expect(await practice.practised(Language.fr), isEmpty);
  });

  test('keeps an unmarked sense among the practised as unmarked', () async {
    await words.insertWord(twoSenseRun().word);
    final senses = (await words.findWord('run-id'))!.groups.single.senses!;
    final ids = [for (final sense in senses) sense.id];
    await words.setLearning('run-id', ids, isLearning: true);
    await answer(ids.first);

    await words.setLearning('run-id', [ids.first], isLearning: false);

    final sense = (await practice.practised(Language.en)).single;
    expect(sense.isMarked, isFalse);
  });

  test('names the senses answered in an exercise that day', () async {
    final senseId = await insertMarked(words, englishReceive().word);

    Future<Set<String>> answered(ExerciseType exercise) =>
        practice.answeredSenses(
          exercise,
          Language.en,
          from: DateTime(2026, 3, 10),
          to: DateTime(2026, 3, 11),
        );

    await answer(senseId, mode: PracticeMode.repeat);
    expect(await answered(ExerciseType.cards), isEmpty);

    await answer(senseId, mode: PracticeMode.extra);
    expect(await answered(ExerciseType.cards), {senseId});
    expect(await answered(ExerciseType.gaps), isEmpty);
  });

  test('offers no word without a marked sense', () async {
    await words.insertWord(englishReceive().word);

    expect(await practice.words(Language.en), isEmpty);
  });

  test('counts distinct words answered in the portion of a day', () async {
    final senseId = await insertMarked(words, englishReceive().word);

    await answer(senseId, isCheck: true);
    await answer(senseId);
    await answer(senseId, mode: PracticeMode.extra);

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
    final senseId = await insertMarked(words, word);
    await answer(senseId);

    await words.delete(word.id);

    expect(await practice.progressOf(senseId), isNull);
    expect(await database.select(database.reviewEvents).get(), isEmpty);
  });

  test('ignores an answer for a deleted word', () async {
    await answer('gone');

    expect(await database.select(database.reviewEvents).get(), isEmpty);
  });
}
