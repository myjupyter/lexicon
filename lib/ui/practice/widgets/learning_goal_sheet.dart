import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/confirmation_dialog.dart';
import 'package:lexicon/ui/core/section_title.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/practice/view_models/learning_goal_bloc.dart';
import 'package:lexicon/ui/practice/widgets/practice_choices.dart';

class LearningGoalButton extends StatelessWidget {
  const LearningGoalButton({super.key, required this.language});

  final Language language;

  void _open(BuildContext context) => showAdaptiveModal<void>(
    context,
    showDragHandle: true,
    builder: (context) => BlocProvider(
      create: (context) => LearningGoalBloc(
        practice: context.read<Practice>(),
        language: language,
      )..add(const LearningGoalRequested()),
      child: const _LearningGoalSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Learning goal',
      icon: const Icon(Icons.flag_outlined),
      onPressed: () => _open(context),
    );
  }
}

class _LearningGoalSheet extends StatelessWidget {
  const _LearningGoalSheet();

  Future<void> _confirm(BuildContext context, GoalChange change) async {
    final bloc = context.read<LearningGoalBloc>();
    final (goal: _, :returning) = change;
    final meanings = returning == 1
        ? '1 learned meaning'
        : '$returning learned meanings';
    final isConfirmed = await ConfirmationDialog.show(
      context,
      title: 'Change the learning goal?',
      message: '$meanings will return to learning.',
      confirmLabel: 'Change',
    );
    if (!bloc.isClosed) {
      bloc.add(GoalChangeAnswered(isConfirmed: isConfirmed));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LearningGoalBloc, LearningGoalState>(
      listenWhen: (previous, current) =>
          current.pending != null && previous.pending != current.pending,
      listener: (context, state) => _confirm(context, state.pending!),
      builder: (context, state) {
        final goal = state.goal;
        if (goal == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final bloc = context.read<LearningGoalBloc>();
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomSafePadding(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Learning goal', style: theme.panelTitleStyle),
              ),
              const SectionTitle('Exercises'),
              for (final exercise in ExerciseType.values)
                CheckboxListTile(
                  title: Text(exerciseName(exercise)),
                  subtitle: Text(
                    'Learns a meaning up to ${exercise.ceiling} points',
                  ),
                  value: goal.exercises.contains(exercise),
                  onChanged:
                      goal.exercises.length == 1 &&
                          goal.exercises.contains(exercise)
                      ? null
                      : (_) => bloc.add(ExerciseToggled(exercise)),
                ),
              const SectionTitle('Extra repetitions'),
              NumberChoices(
                values: [
                  for (var count = 0; count <= maxExtraRepetitions; count++)
                    count,
                ],
                selected: goal.extraRepetitions,
                label: (count) => '$count',
                onSelected: (count) =>
                    bloc.add(ExtraRepetitionsSelected(count)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  'Right answers without help that a meaning needs before it '
                  'moves on. They are days apart: 9 days at 6 points, 21 days '
                  'at 8.',
                  style: theme.translationStyle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
