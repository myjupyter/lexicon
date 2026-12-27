import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../core/adaptive_modal.dart';
import '../../core/section_title.dart';
import '../view_models/exercise_settings_bloc.dart';
import 'practice_choices.dart';

const _batchSizes = [5, 10, 15, 20, 30, 50];
const _checkIntervals = [14, 30, 60, 90];
const _defaultCheckInterval = 30;

class ExerciseSettingsScreen extends StatelessWidget {
  const ExerciseSettingsScreen({super.key});

  static Route<void> route(
    BuildContext context,
    ExerciseType exercise,
    Language language,
  ) => adaptiveScreenRoute(
    context,
    builder: (context) => BlocProvider(
      create: (context) => ExerciseSettingsBloc(
        practice: context.read<Practice>(),
        exercise: exercise,
        language: language,
      )..add(const ExerciseSettingsRequested()),
      child: const ExerciseSettingsScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise settings')),
      body: BlocBuilder<ExerciseSettingsBloc, ExerciseSettingsState>(
        builder: (context, state) => switch (state.settings) {
          null => const Center(child: CircularProgressIndicator()),
          final settings => ListView(
            padding: EdgeInsets.only(
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              const SectionTitle('Words per portion'),
              NumberChoices(
                values: _batchSizes,
                selected: settings.batchSize,
                label: (size) => '$size',
                onSelected: (size) => context.read<ExerciseSettingsBloc>().add(
                  BatchSizeSelected(size),
                ),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Check learned words'),
                subtitle: const Text(
                  'Bring learned words back from time to time.',
                ),
                value: settings.checkLearnedDays != null,
                onChanged: (isOn) => context.read<ExerciseSettingsBloc>().add(
                  CheckLearnedSelected(isOn ? _defaultCheckInterval : null),
                ),
              ),
              if (settings.checkLearnedDays case final days?)
                NumberChoices(
                  values: _checkIntervals,
                  selected: days,
                  label: (value) => 'After $value days',
                  onSelected: (value) => context
                      .read<ExerciseSettingsBloc>()
                      .add(CheckLearnedSelected(value)),
                ),
            ],
          ),
        },
      ),
    );
  }
}
