import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/practice/view_models/learning_goal_bloc.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

class _SlowRelearn extends FakePracticeRepository {
  _SlowRelearn(super.saved);

  @override
  Future<void> saveLearned(
    List<SenseProgress> changed, {
    required DateTime now,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await super.saveLearned(changed, now: now);
  }
}

void main() {
  const senseId = 'word-0-sense';
  const cardsOnly = LearningGoal(exercises: {ExerciseType.cards});

  late FakePracticeRepository repository;
  late LearningGoalBloc bloc;

  setUp(() async {
    repository = _SlowRelearn(
      FakeWordRepository([SavedWord(word: numberedWord(0))]),
    );
    bloc = LearningGoalBloc(
      practice: fakePractice(repository, DateTime.now),
      language: Language.en,
    );
    addTearDown(bloc.close);
  });

  void have(int score, {bool learned = false}) {
    repository.progress[senseId] = SenseProgress(
      senseId: senseId,
      score: score,
      fullStreak: 2,
      dueDay: 0,
      learnedAt: learned ? DateTime(2026) : null,
    );
  }

  Future<void> send(LearningGoalEvent event) async {
    bloc.add(event);
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  test('loads the goal', () async {
    await send(const LearningGoalRequested());

    expect(bloc.state.goal, const LearningGoal());
  });

  test('saves the extra repetitions', () async {
    await send(const LearningGoalRequested());

    await send(const ExtraRepetitionsSelected(2));

    expect(repository.savedGoals[Language.en]!.extraRepetitions, 2);
  });

  test('keeps the last exercise chosen', () async {
    repository.savedGoals[Language.en] = cardsOnly;
    await send(const LearningGoalRequested());

    await send(const ExerciseToggled(ExerciseType.cards));

    expect(bloc.state.goal, cardsOnly);
  });

  for (final isConfirmed in [true, false]) {
    test('asks before senses return, confirmed: $isConfirmed', () async {
      repository.savedGoals[Language.en] = cardsOnly;
      have(6, learned: true);
      await send(const LearningGoalRequested());

      await send(const ExerciseToggled(ExerciseType.gaps));
      expect(bloc.state.pending?.returning, 1);
      expect(repository.savedGoals[Language.en], cardsOnly);

      await send(GoalChangeAnswered(isConfirmed: isConfirmed));

      expect(bloc.state.pending, isNull);
      expect(
        repository.savedGoals[Language.en],
        isConfirmed ? const LearningGoal() : cardsOnly,
      );
      expect(repository.progress[senseId]!.isLearned, !isConfirmed);
    });
  }

  test('saves two quick changes in order', () async {
    have(6);
    await send(const LearningGoalRequested());

    bloc.add(const ExerciseToggled(ExerciseType.gaps));
    await send(const ExerciseToggled(ExerciseType.gaps));

    expect(repository.savedGoals[Language.en], bloc.state.goal);
    expect(bloc.state.pending?.returning, 1);
  });
}
