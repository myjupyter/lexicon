import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/ui/app/view_models/learning_goals_bloc.dart';

import '../../../testing/fakes.dart';

void main() {
  test('follows the saved goals', () async {
    const cardsOnly = LearningGoal(exercises: {ExerciseType.cards});
    final repository = FakePracticeRepository();
    final bloc = LearningGoalsBloc(fakePractice(repository, DateTime.now));
    addTearDown(bloc.close);

    bloc.add(const LearningGoalsRequested());
    await pumpEventQueue();
    expect(bloc.state.goalOf(Language.fr), const LearningGoal());

    await repository.saveGoal(Language.fr, cardsOnly);
    await pumpEventQueue();

    expect(bloc.state.goalOf(Language.fr), cardsOnly);
    expect(bloc.state.goalOf(Language.en), const LearningGoal());
  });
}
