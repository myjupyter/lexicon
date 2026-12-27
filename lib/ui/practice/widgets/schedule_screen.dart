import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../core/adaptive_modal.dart';
import '../../core/section_title.dart';
import '../view_models/schedule_bloc.dart';
import 'practice_choices.dart';

const _batchSizes = [5, 10, 15, 20, 30, 50];
const _checkIntervals = [14, 30, 60, 90];
const _defaultCheckInterval = 30;

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static Route<void> route(
    BuildContext context,
    ExerciseType exercise,
    Language language,
  ) => adaptiveScreenRoute(
    context,
    builder: (context) => BlocProvider(
      create: (context) => ScheduleBloc(
        practice: context.read<Practice>(),
        exercise: exercise,
        language: language,
      )..add(const ScheduleRequested()),
      child: const ScheduleScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: BlocBuilder<ScheduleBloc, ScheduleState>(
        builder: (context, state) => switch (state.schedule) {
          null => const Center(child: CircularProgressIndicator()),
          final schedule => ListView(
            padding: EdgeInsets.only(
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              const SectionTitle('Practice days'),
              _Weekdays(selected: schedule.weekdays),
              const SectionTitle('Words per portion'),
              NumberChoices(
                values: _batchSizes,
                selected: schedule.batchSize,
                label: (size) => '$size',
                onSelected: (size) =>
                    context.read<ScheduleBloc>().add(BatchSizeSelected(size)),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Check learned words'),
                subtitle: const Text(
                  'Bring learned words back from time to time.',
                ),
                value: schedule.checkLearnedDays != null,
                onChanged: (isOn) => context.read<ScheduleBloc>().add(
                  CheckLearnedSelected(isOn ? _defaultCheckInterval : null),
                ),
              ),
              if (schedule.checkLearnedDays case final days?)
                NumberChoices(
                  values: _checkIntervals,
                  selected: days,
                  label: (value) => 'After $value days',
                  onSelected: (value) => context.read<ScheduleBloc>().add(
                    CheckLearnedSelected(value),
                  ),
                ),
            ],
          ),
        },
      ),
    );
  }
}

class _Weekdays extends StatelessWidget {
  const _Weekdays({required this.selected});

  final Set<int> selected;

  @override
  Widget build(BuildContext context) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (index, name) in names.indexed)
            FilterChip(
              label: Text(name),
              selected: selected.contains(index + 1),
              onSelected: (_) =>
                  context.read<ScheduleBloc>().add(WeekdayToggled(index + 1)),
            ),
        ],
      ),
    );
  }
}
