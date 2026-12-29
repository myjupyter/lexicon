import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/use_cases/context/text_translator.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/adaptive_modal.dart';
import '../../core/missing_key_dialog.dart';
import '../../core/run_state_text.dart';
import '../../core/theme.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../view_models/from_text_bloc.dart';
import 'selectable_words.dart';

class FromTextScreen extends StatefulWidget {
  const FromTextScreen({super.key});

  static Route<FromTextSaved> route(BuildContext context, Language language) =>
      adaptiveScreenRoute(
        context,
        // A stray click outside must not discard the typed text.
        barrierDismissible: false,
        builder: (context) => BlocProvider(
          create: (context) => FromTextBloc(
            language: language,
            translator: context.read<TextTranslator>(),
            settings: context.read<SettingsRepository>(),
            queue: context.read<WordQueue>(),
          ),
          child: const FromTextScreen(),
        ),
      );

  static Future<bool> open(BuildContext context, Language language) async {
    final saved = await Navigator.push(context, route(context, language));
    if (saved == null) return false;
    if (saved.needsApiKey && context.mounted) {
      final shouldOpenSettings = await MissingKeyDialog.show(
        context,
        savedMessage:
            'Your words are saved and will be filled once you add a key.',
      );
      if (shouldOpenSettings && context.mounted) {
        await Navigator.push(context, AiModelScreen.route());
      }
    }
    return true;
  }

  @override
  State<FromTextScreen> createState() => _FromTextScreenState();
}

class _FromTextScreenState extends State<FromTextScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FromTextBloc, FromTextState>(
      listenWhen: (_, state) => state is FromTextSaved,
      listener: (context, state) => Navigator.pop(context, state),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          leading: isDesktop ? const CloseButton() : null,
          title: const Text('From text'),
        ),
        body: SafeArea(
          child: switch (state) {
            FromTextEntering() => _TextInput(controller: _controller),
            FromTextSelecting() => _Selection(state),
            FromTextSaved() => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    const limit = FromTextBloc.maxTextLength;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final length = value.text.trim().runes.length;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 6,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Text',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  counterText: '$length / $limit',
                  errorText: length > limit
                      ? 'The text is too long. Use up to $limit characters.'
                      : null,
                  errorMaxLines: 2,
                ),
              ),
              FilledButton(
                onPressed: FromTextBloc.canConfirm(value.text)
                    ? () => context.read<FromTextBloc>().add(
                        FromTextConfirmed(value.text),
                      )
                    : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Selection extends StatelessWidget {
  const _Selection(this.state);

  final FromTextSelecting state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<FromTextBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                  selected: state.selectedTokens,
                  onTap: (index) => bloc.add(FromTextWordTapped(index)),
                ),
                _Translation(state.translation),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        if (state.isExpressionMode) const _ExpressionHint(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _ExpressionButton(isActive: state.isExpressionMode),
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
    );
  }
}

class _ExpressionButton extends StatelessWidget {
  const _ExpressionButton({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    void toggle() =>
        context.read<FromTextBloc>().add(const FromTextExpressionModeToggled());
    return isActive
        ? FilledButton.icon(
            onPressed: toggle,
            icon: const Icon(Icons.check),
            label: const Text('Done'),
          )
        : OutlinedButton.icon(
            onPressed: toggle,
            icon: const Icon(Icons.link),
            label: const Text('Select expression'),
          );
  }
}

class _ExpressionHint extends StatelessWidget {
  const _ExpressionHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Text(
          'Tap several words to join them into one expression, even if they '
          'are apart. Tap “Done” when you are finished.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.accentText,
          ),
        ),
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
