import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/notifications/reminder_service.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../core/adaptive_modal.dart';
import '../../core/section_title.dart';
import '../view_models/schedule_bloc.dart';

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
        reminders: context.read<ReminderService>(),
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
              _Choices(
                values: _batchSizes,
                selected: schedule.batchSize,
                label: (size) => '$size',
                onSelected: (size) =>
                    context.read<ScheduleBloc>().add(BatchSizeSelected(size)),
              ),
              if (context.read<ScheduleBloc>().canRemind) ...[
                const Divider(),
                _Reminder(
                  schedule: schedule,
                  isPermissionRefused: state.isPermissionRefused,
                ),
              ],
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
                _Choices(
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

class _Reminder extends StatelessWidget {
  const _Reminder({required this.schedule, required this.isPermissionRefused});

  final PracticeSchedule schedule;
  final bool isPermissionRefused;

  Future<void> _pickTime(BuildContext context, TimeOfDay current) async {
    final bloc = context.read<ScheduleBloc>();
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null && !bloc.isClosed) {
      bloc.add(
        ReminderTimeSelected(
          picked.hour * TimeOfDay.minutesPerHour + picked.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = TimeOfDay(
      hour: schedule.reminderMinutes ~/ TimeOfDay.minutesPerHour,
      minute: schedule.reminderMinutes % TimeOfDay.minutesPerHour,
    );
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Reminder'),
          subtitle: isPermissionRefused
              ? Text(
                  'Notifications are not allowed. Allow them for Lexicon in '
                  'your system settings, then switch the reminder on again.',
                  style: TextStyle(color: theme.colorScheme.error),
                )
              : const Text('Notify on practice days.'),
          value: schedule.reminderEnabled,
          onChanged: (isOn) =>
              context.read<ScheduleBloc>().add(ReminderToggled(isOn: isOn)),
        ),
        if (schedule.reminderEnabled)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Time'),
            trailing: Text(
              time.format(context),
              style: theme.textTheme.titleMedium,
            ),
            onTap: () => _pickTime(context, time),
          ),
      ],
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

class _Choices extends StatelessWidget {
  const _Choices({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<int> values;
  final int selected;
  final String Function(int value) label;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            ChoiceChip(
              label: Text(label(value)),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );
  }
}
