import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../../domain/use_cases/practice/reminders.dart';
import '../../core/adaptive_grid.dart';
import '../../core/bottom_safe_padding.dart';
import '../../core/flat_card.dart';
import '../../core/page_app_bar.dart';
import '../view_models/check_learned_bloc.dart';
import '../view_models/practice_bloc.dart';
import '../view_models/reminder_bloc.dart';
import 'card_session_screen.dart';
import 'check_learned_sheet.dart';
import 'exercise_settings_sheet.dart';
import 'gap_session_screen.dart';
import 'reminder_sheet.dart';

String exerciseName(ExerciseType exercise) => switch (exercise) {
  ExerciseType.cards => 'Cards',
  ExerciseType.gaps => 'Fill the gaps',
};

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  static Route<void> route(Language language) => MaterialPageRoute(
    builder: (context) => MultiBlocProvider(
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
      appBar: PageAppBar(
        title: 'Practice',
        actions: [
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
            Text('$answered of ${status.size}'),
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
