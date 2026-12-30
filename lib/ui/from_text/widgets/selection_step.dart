import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/run_state_text.dart';
import 'package:lexicon/ui/core/window_frame.dart';
import 'package:lexicon/ui/from_text/view_models/from_text_bloc.dart';
import 'package:lexicon/ui/from_text/widgets/selectable_words.dart';
import 'package:lexicon/ui/from_text/widgets/selection_panel.dart';

/// Leaves a few lines of text readable above the panel.
const _minHeight = 420.0;

class SelectionStep extends StatelessWidget {
  const SelectionStep(this.state, {super.key});

  final FromTextSelecting state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<FromTextBloc>();
    return WindowFrame(
      title: 'From text',
      minHeight: _minHeight,
      onBack: () => bloc.add(const FromTextBackRequested()),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Tap the words you don’t know. '
                'Several words can make one expression.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SelectableWords(
              key: ValueKey(state.text),
              text: state.text,
              tokens: state.tokens,
              marked: state.itemTokens,
              open: state.open,
              onTap: (index) => bloc.add(FromTextWordTapped(index)),
            ),
            _Translation(state.translation),
          ],
        ),
      ),
      bottom: SelectionPanel(state),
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
      Translated(:final translation) => FlatCard(
        color: theme.colorScheme.surfaceContainerHigh,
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
