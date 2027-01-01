import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/ui/core/adaptive_grid.dart';
import 'package:lexicon/ui/core/app_drawer.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/practice/view_models/check_learned_bloc.dart';
import 'package:lexicon/ui/practice/view_models/practice_bloc.dart';
import 'package:lexicon/ui/practice/view_models/reminder_bloc.dart';
import 'package:lexicon/ui/practice/widgets/card_session_screen.dart';
import 'package:lexicon/ui/practice/widgets/check_learned_sheet.dart';
import 'package:lexicon/ui/practice/widgets/exercise_settings_sheet.dart';
import 'package:lexicon/ui/practice/widgets/gap_session_screen.dart';
import 'package:lexicon/ui/practice/widgets/learning_goal_sheet.dart';
import 'package:lexicon/ui/practice/widgets/practice_card_parts.dart';
import 'package:lexicon/ui/practice/widgets/practice_choices.dart';
import 'package:lexicon/ui/practice/widgets/reminder_sheet.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  /// A section of the drawer, not a sub-page: it appears at once and has no
  /// swipe back, which on iOS would take the edge swipe away from the drawer.
  static Route<void> route(Language language) => PageRouteBuilder(
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PracticeBloc(
            practice: context.read<Practice>(),
            language: language,
          )..add(const PracticeRequested()),
        ),
        BlocProvider(
          create: (context) =>
              CheckLearnedBloc(practice: context.read<Practice>())
                ..add(const CheckLearnedRequested()),
        ),
        BlocProvider(
          create: (context) =>
              ReminderBloc(reminders: context.read<Reminders>())
                ..add(const ReminderRequested()),
        ),
      ],
      child: const PracticeScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(current: AppSection.practice),
      appBar: PageAppBar(
        title: 'Practice',
        actions: [
          LearningGoalButton(language: context.read<PracticeBloc>().language),
          const CheckLearnedButton(),
          if (context.read<Reminders>().isSupported) const ReminderButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<PracticeBloc, PracticeState>(
        builder: (context, state) => switch (state.exercises) {
          null => const Center(child: CircularProgressIndicator()),
          final exercises => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              bottomSafePadding(context),
            ),
            child: AdaptiveGrid(
              children: [
                for (final status in exercises) _ExerciseCard(status: status),
              ],
            ),
          ),
        },
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.status});

  final ExerciseStatus status;

  void _start(BuildContext context, SessionKind kind) {
    final language = context.read<PracticeBloc>().language;
    Navigator.push(context, switch (status.exercise) {
      ExerciseType.cards => CardSessionScreen.route(context, language, kind),
      ExerciseType.gaps => GapSessionScreen.route(context, language, kind),
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answered = min(status.answered, status.size);
    return FlatCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exerciseName(status.exercise),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Exercise settings',
                  icon: const Icon(Icons.tune),
                  onPressed: () => showExerciseSettings(
                    context,
                    title: exerciseName(status.exercise),
                    exercise: status.exercise,
                    language: context.read<PracticeBloc>().language,
                  ),
                ),
              ],
            ),
            Row(
              spacing: 12,
              children: [
                Text('$answered of ${status.size}'),
                if (status.daysToNext case final days?)
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Notice(
                        days == 1
                            ? 'Next words tomorrow'
                            : 'Next words in $days days',
                        isCompact: true,
                      ),
                    ),
                  ),
              ],
            ),
            LinearProgressIndicator(value: answered / status.size),
            FilledButton(
              onPressed: status.canStart
                  ? () => _start(context, SessionKind.today)
                  : null,
              child: const Text('Start'),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: status.canExtra
                      ? () => _start(context, SessionKind.extra)
                      : null,
                  child: const Text('Another portion'),
                ),
                OutlinedButton(
                  onPressed: status.canRepeat
                      ? () => _start(context, SessionKind.repeat)
                      : null,
                  child: const Text('Repeat practised'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
