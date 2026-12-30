import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/section_title.dart';
import 'package:lexicon/ui/practice/view_models/reminder_bloc.dart';
import 'package:lexicon/ui/practice/widgets/practice_choices.dart';

const _weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

TimeOfDay _timeOf(int minutes) => TimeOfDay(
  hour: minutes ~/ TimeOfDay.minutesPerHour,
  minute: minutes % TimeOfDay.minutesPerHour,
);

class ReminderButton extends StatelessWidget {
  const ReminderButton({super.key});

  void _open(BuildContext context) {
    final bloc = context.read<ReminderBloc>();
    showAdaptiveModal<void>(
      context,
      showDragHandle: true,
      builder: (context) =>
          BlocProvider.value(value: bloc, child: const _ReminderSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Reminder',
      icon: const Icon(Icons.alarm),
      onPressed: () => _open(context),
    );
  }
}

class _ReminderSheet extends StatelessWidget {
  const _ReminderSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReminderBloc, ReminderState>(
      builder: (context, state) {
        final reminder = state.reminder;
        if (reminder == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final bloc = context.read<ReminderBloc>();
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomSafePadding(context, 0)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                title: const Text('Reminder'),
                subtitle: state.isPermissionRefused
                    ? Text(
                        'Notifications are not allowed. Allow them for '
                        'Lexicon in your system settings, then switch the '
                        'reminder on again.',
                        style: TextStyle(color: theme.colorScheme.error),
                      )
                    : const Text('Notify on the chosen days.'),
                value: reminder.isEnabled,
                onChanged: (isOn) => bloc.add(ReminderToggled(isOn: isOn)),
              ),
              if (reminder.isEnabled) ..._settings(context, reminder),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _settings(BuildContext context, PracticeReminder reminder) {
    final theme = Theme.of(context);
    final bloc = context.read<ReminderBloc>();
    final count = reminder.count;
    final times = [
      for (final minutes in reminder.times) _timeOf(minutes).format(context),
    ].join(', ');
    return [
      const SectionTitle('Reminder days'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, name) in _weekdayNames.indexed)
              FilterChip(
                label: Text(name),
                selected: reminder.weekdays.contains(index + 1),
                onSelected: (_) => bloc.add(ReminderWeekdayToggled(index + 1)),
              ),
          ],
        ),
      ),
      const SectionTitle('Times a day'),
      NumberChoices(
        values: [for (var i = 1; i <= PracticeReminder.maxCount; i++) i],
        selected: count,
        label: (value) => '$value×',
        onSelected: (value) => bloc.add(ReminderCountSelected(value)),
      ),
      _TimeTile(
        title: count == 1 ? 'Time' : 'From',
        time: _timeOf(reminder.fromMinutes),
        onPicked: ReminderStartSelected.new,
      ),
      if (count > 1)
        _TimeTile(
          title: 'To',
          time: _timeOf(reminder.toMinutes),
          onPicked: ReminderEndSelected.new,
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Text(
          count == 1 ? 'Once a day at $times' : '$count times a day: $times',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ];
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.title,
    required this.time,
    required this.onPicked,
  });

  final String title;
  final TimeOfDay time;
  final ReminderEvent Function(int minutes) onPicked;

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<ReminderBloc>();
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked != null && !bloc.isClosed) {
      bloc.add(
        onPicked(picked.hour * TimeOfDay.minutesPerHour + picked.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.schedule),
      title: Text(title),
      trailing: Text(
        time.format(context),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: () => _pick(context),
    );
  }
}
