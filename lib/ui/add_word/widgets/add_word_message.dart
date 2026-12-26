import 'package:material_ui/material_ui.dart';

import '../../../domain/use_cases/analyze_word.dart';
import '../view_models/add_word_bloc.dart';

enum _FailureAction { none, retry, openSettings }

class AddWordMessage extends StatelessWidget {
  const AddWordMessage({
    super.key,
    required this.state,
    required this.onAcceptSuggestion,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final AddWordState state;
  final ValueChanged<String> onAcceptSuggestion;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) => switch (state) {
    AddWordMisspelled(:final suggestion) => _MessageCard(
      text: 'Did you mean “$suggestion”?',
      isError: false,
      actionLabel: 'Use “$suggestion”',
      onAction: () => onAcceptSuggestion(suggestion),
    ),
    AddWordFailed(:final failure) => _failureCard(failure),
    AddWordEditing() ||
    AddWordAnalyzing() ||
    AddWordCompleted() => const SizedBox.shrink(),
  };

  Widget _failureCard(AddWordFailure failure) {
    final (actionLabel, onAction) = switch (_actionFor(failure)) {
      _FailureAction.none => (null, null),
      _FailureAction.retry => ('Retry', onRetry),
      _FailureAction.openSettings => ('Open settings', onOpenSettings),
    };
    return _MessageCard(
      text: _textFor(failure),
      isError: true,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  _FailureAction _actionFor(AddWordFailure failure) => switch (failure) {
    AddWordFailure.invalidOutput ||
    AddWordFailure.network ||
    AddWordFailure.serverError ||
    AddWordFailure.unexpected => _FailureAction.retry,
    AddWordFailure.invalidKey ||
    AddWordFailure.missingKey ||
    AddWordFailure.regionUnsupported => _FailureAction.openSettings,
    AddWordFailure.wrongLanguage ||
    AddWordFailure.notAWord ||
    AddWordFailure.tooLong ||
    AddWordFailure.rateLimited ||
    AddWordFailure.blocked => _FailureAction.none,
  };

  String _textFor(AddWordFailure failure) => switch (failure) {
    AddWordFailure.wrongLanguage => 'This is not an English word.',
    AddWordFailure.notAWord => 'This does not look like a word.',
    AddWordFailure.tooLong =>
      'The input is too long. '
          'Use up to ${AnalyzeWord.maxInputLength} characters.',
    AddWordFailure.invalidOutput => 'The model returned an invalid response.',
    AddWordFailure.network => 'Analysis needs an internet connection.',
    AddWordFailure.rateLimited => 'The free limit is reached. Try again later.',
    AddWordFailure.invalidKey => 'Your Gemini API key is invalid.',
    AddWordFailure.missingKey => 'Add a Gemini API key first.',
    AddWordFailure.regionUnsupported => 'Gemini is unavailable in your region.',
    AddWordFailure.blocked => 'The request was blocked by safety filters.',
    AddWordFailure.serverError => 'Gemini is having problems right now.',
    AddWordFailure.unexpected => 'Something went wrong.',
  };
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.text,
    required this.isError,
    this.actionLabel,
    this.onAction,
  });

  final String text;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = isError
        ? colors.onErrorContainer
        : colors.onSecondaryContainer;
    return Semantics(
      liveRegion: true,
      child: Card.filled(
        margin: EdgeInsets.zero,
        color: isError ? colors.errorContainer : colors.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: TextStyle(color: foreground)),
              if (actionLabel case final actionLabel?)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: foreground,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: onAction,
                  child: Text(actionLabel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
