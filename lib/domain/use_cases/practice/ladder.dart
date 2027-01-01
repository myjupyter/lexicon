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
  Set<String> answered = const {},
}) => [
  for (final sense in marked)
    if (answered.contains(sense.id) || _takes(sense.progress, exercise, goal))
      sense,
];

bool _takes(
  SenseProgress? progress,
  ExerciseType exercise,
  LearningGoal goal,
) =>
    progress == null ||
    progress.isLearned ||
    exercise == goal.lastExercise ||
    !hasPassed(progress, exercise, goal);
