import 'package:lexicon/domain/models/practice.dart';

bool hasPassed(
  SenseProgress progress,
  ExerciseType exercise,
  LearningGoal goal,
) =>
    progress.score > exercise.ceiling ||
    progress.score == exercise.ceiling &&
        progress.confirmations >= goal.extraRepetitions;

List<MarkedSense> takenSenses(
  List<MarkedSense> marked, {
  required ExerciseType exercise,
  required LearningGoal goal,
  required int today,
}) => [
  for (final sense in marked)
    if (_takes(sense.progress, exercise, goal, today)) sense,
];

bool _takes(
  SenseProgress? progress,
  ExerciseType exercise,
  LearningGoal goal,
  int today,
) =>
    progress == null ||
    progress.isLearned ||
    progress.lastScoredDay == today && progress.dueDayIn(exercise) > today ||
    exercise == goal.lastExercise ||
    !hasPassed(progress, exercise, goal);
