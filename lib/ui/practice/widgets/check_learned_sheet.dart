import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/practice/view_models/check_learned_bloc.dart';
import 'package:lexicon/ui/practice/widgets/practice_choices.dart';

const _checkIntervals = [14, 30, 60, 90];
const _defaultCheckInterval = 30;

class CheckLearnedButton extends StatelessWidget {
  const CheckLearnedButton({super.key});

  void _open(BuildContext context) {
    final bloc = context.read<CheckLearnedBloc>();
    showAdaptiveModal<void>(
      context,
      showDragHandle: true,
      builder: (context) =>
          BlocProvider.value(value: bloc, child: const _CheckLearnedSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Check learned words',
      icon: const Icon(Icons.school_outlined),
      onPressed: () => _open(context),
    );
  }
}

class _CheckLearnedSheet extends StatelessWidget {
  const _CheckLearnedSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckLearnedBloc, CheckLearnedState>(
      builder: (context, state) {
        final bloc = context.read<CheckLearnedBloc>();
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomSafePadding(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                title: const Text('Check learned words'),
                subtitle: const Text(
                  'Bring learned words back from time to time, in every '
                  'exercise and language.',
                ),
                value: state.days != null,
                onChanged: (isOn) => bloc.add(
                  CheckLearnedSelected(isOn ? _defaultCheckInterval : null),
                ),
              ),
              if (state.days case final days?)
                NumberChoices(
                  values: _checkIntervals,
                  selected: days,
                  label: (value) => 'After $value days',
                  onSelected: (value) => bloc.add(CheckLearnedSelected(value)),
                ),
            ],
          ),
        );
      },
    );
  }
}
