import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/app/view_models/learning_goals_bloc.dart';
import 'package:lexicon/ui/core/score_ring.dart';

class LearningRing extends StatelessWidget {
  const LearningRing(
    this.score, {
    super.key,
    required this.language,
    required this.isLearned,
    this.size = ScoreRingSize.small,
  });

  final int score;
  final Language language;
  final bool isLearned;
  final ScoreRingSize size;

  @override
  Widget build(BuildContext context) {
    return ScoreRing(
      score,
      goal: context.select(
        (LearningGoalsBloc bloc) => bloc.state.goalOf(language).score,
      ),
      isLearned: isLearned,
      size: size,
    );
  }
}
