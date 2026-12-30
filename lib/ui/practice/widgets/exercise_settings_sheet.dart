import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../core/adaptive_modal.dart';
import '../../core/bottom_safe_padding.dart';
import '../../core/section_title.dart';
import '../view_models/exercise_settings_bloc.dart';
import 'practice_choices.dart';

const _batchSizes = [5, 10, 15, 20, 30, 50];

Future<void> showExerciseSettings(
  BuildContext context, {
  required String title,
  required ExerciseType exercise,
  required Language language,
}) => showAdaptiveModal<void>(
  context,
  showDragHandle: true,
  builder: (context) => BlocProvider(
    create: (context) => ExerciseSettingsBloc(
      practice: context.read<Practice>(),
      exercise: exercise,
      language: language,
    )..add(const ExerciseSettingsRequested()),
    child: _ExerciseSettingsSheet(title: title),
  ),
);

class _ExerciseSettingsSheet extends StatelessWidget {
  const _ExerciseSettingsSheet({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExerciseSettingsBloc, ExerciseSettingsState>(
      builder: (context, state) {
        final settings = state.settings;
        if (settings == null) return const SizedBox.shrink();
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomSafePadding(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SectionTitle('Words per portion'),
              NumberChoices(
                values: _batchSizes,
                selected: settings.batchSize,
                label: (size) => '$size',
                onSelected: (size) => context.read<ExerciseSettingsBloc>().add(
                  BatchSizeSelected(size),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
