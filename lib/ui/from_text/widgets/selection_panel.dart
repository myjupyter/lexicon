import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/use_cases/word_queue.dart';
import '../view_models/from_text_bloc.dart';

class SelectionPanel extends StatelessWidget {
  const SelectionPanel(this.state, {super.key});

  final FromTextSelecting state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = state.items.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Divider(height: 1, color: theme.colorScheme.outline),
        if (state.open.isEmpty && state.items.isEmpty) const _NothingSelected(),
        if (state.open.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _NewExpression(state.expressionOf(state.open).text),
          ),
        if (state.items.isNotEmpty) _Items(state),
        if (state.problem case final problem?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Semantics(
              liveRegion: true,
              child: Text(
                switch (problem) {
                  FromTextProblem.expressionTooLong =>
                    'Use up to ${WordQueue.maxInputLength} characters '
                        'for one expression.',
                  FromTextProblem.saveFailed => 'Something went wrong.',
                },
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton(
            onPressed: count == 0 || state.isSaving
                ? null
                : () => context.read<FromTextBloc>().add(
                    const FromTextSaveRequested(),
                  ),
            child: Text(count == 0 ? 'Save words' : 'Save words · $count'),
          ),
        ),
      ],
    );
  }
}

class _NothingSelected extends StatelessWidget {
  const _NothingSelected();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Center(
        heightFactor: 1,
        child: Text(
          'Nothing selected yet',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _NewExpression extends StatelessWidget {
  const _NewExpression(this.expression);

  final String expression;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<FromTextBloc>();
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 10, 8),
        child: Row(
          spacing: 4,
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New expression',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      expression,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Clear expression',
              icon: const Icon(Icons.close),
              onPressed: () => bloc.add(const FromTextExpressionCleared()),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () => bloc.add(const FromTextExpressionCompleted()),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Items extends StatelessWidget {
  const _Items(this.state);

  final FromTextSelecting state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        scrollbars: false,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 16,
          children: [
            for (final (index, expression) in state.expressions.indexed)
              InputChip(
                label: Text(expression.text),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                padding: const EdgeInsets.all(8),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                color: const WidgetStatePropertyAll(Colors.transparent),
                side: BorderSide(color: theme.colorScheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () => context.read<FromTextBloc>().add(
                  FromTextSelectionRemoved(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
