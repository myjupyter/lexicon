import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/use_cases/context/text_translator.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/run_state_text.dart';
import '../../core/window_frame.dart';
import '../view_models/from_text_bloc.dart';
import 'selectable_words.dart';

class SelectionStep extends StatelessWidget {
  const SelectionStep(this.state, {super.key});

  final FromTextSelecting state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<FromTextBloc>();
    return WindowFrame(
      title: 'From text',
      onBack: () => bloc.add(const FromTextBackRequested()),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              'Tap the words you don’t know.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SelectableWords(
              key: ValueKey(state.text),
              text: state.text,
              tokens: state.tokens,
              selected: {...state.itemTokens, ...state.open},
              onTap: (index) => bloc.add(FromTextWordTapped(index)),
            ),
            _Translation(state.translation),
          ],
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: state.open.isEmpty
                    ? null
                    : () => bloc.add(const FromTextExpressionCompleted()),
                child: const Text('Done'),
              ),
            ),
          ),
          if (state.items.isNotEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height / 4,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final (index, expression) in state.expressions.indexed)
                      InputChip(
                        label: Text(expression.text),
                        onDeleted: () =>
                            bloc.add(FromTextSelectionRemoved(index)),
                      ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (state.problem case final problem?)
                  Text(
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
                FilledButton(
                  onPressed: state.items.isEmpty || state.isSaving
                      ? null
                      : () => bloc.add(const FromTextSaveRequested()),
                  child: const Text('Save words'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Translation extends StatelessWidget {
  const _Translation(this.translation);

  final TextTranslation? translation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return switch (translation) {
      null => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [Text('Translating…'), LinearProgressIndicator()],
      ),
      TranslationNotNeeded() => const SizedBox.shrink(),
      Translated(:final translation) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(translation, style: theme.textTheme.bodyLarge),
        ),
      ),
      TranslationFailed(:final error) => Row(
        spacing: 8,
        children: [
          Expanded(child: Text('Not translated · ${stepErrorText(error)}')),
          TextButton(
            onPressed: () => context.read<FromTextBloc>().add(
              const FromTextTranslationRetried(),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    };
  }
}
