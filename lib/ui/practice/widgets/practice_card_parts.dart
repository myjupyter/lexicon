import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/core/word_labels.dart';

class SessionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SessionAppBar({super.key, required this.title, this.position});

  final String title;
  final (int number, int total)? position;

  @override
  Size get preferredSize => const Size.fromHeight(pageToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return PageAppBar(
      title: title,
      actions: [
        if (position case (final number, final total))
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Text('$number of $total'),
          ),
      ],
    );
  }
}

class PartOfSpeechLabel extends StatelessWidget {
  const PartOfSpeechLabel(
    this.partOfSpeech, {
    super.key,
    required this.isSecondLook,
  });

  final PartOfSpeech partOfSpeech;
  final bool isSecondLook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      isSecondLook ? '${partOfSpeech.label} · Once more' : partOfSpeech.label,
      textAlign: TextAlign.center,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.isCompact = false});

  final String text;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return FlatCard(
      color: colors.secondaryContainer,
      child: Padding(
        padding: isCompact
            ? const EdgeInsets.symmetric(horizontal: 8)
            : const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: isCompact ? 4 : 12,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: isCompact ? 16 : null,
              color: colors.scoreMiddle,
            ),
            Flexible(
              child: Text(
                text,
                maxLines: isCompact ? 1 : null,
                overflow: isCompact ? TextOverflow.ellipsis : null,
                style: isCompact ? theme.textTheme.bodySmall : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScoredTodayNote extends StatelessWidget {
  const ScoredTodayNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Notice(
      'Points for today are already counted. A mistake still lowers them.',
    );
  }
}

class AnswerField extends StatelessWidget {
  const AnswerField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.attemptsLeft,
    this.problem,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;
  final int attemptsLeft;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final attempts = attemptsLeft == 1
        ? '1 attempt left'
        : '$attemptsLeft attempts left';
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: 'Word',
        helperText: attempts,
        errorText: switch (problem) {
          final problem? => '$problem · $attempts',
          null => null,
        },
      ),
    );
  }
}

class SaveError extends StatelessWidget {
  const SaveError({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Could not save the answer, try again',
      textAlign: TextAlign.center,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }
}

class PracticeCardLayout extends StatelessWidget {
  const PracticeCardLayout({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              bottomSafePadding(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}

class ResultTitle extends StatelessWidget {
  const ResultTitle(this.result, {super.key});

  final ReviewResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      switch (result) {
        ReviewResult.typed ||
        ReviewResult.hinted ||
        ReviewResult.chosen => 'Correct',
        ReviewResult.accent => 'Correct, but check the accents',
        ReviewResult.wrongChoice => 'Wrong choice',
        ReviewResult.revealed ||
        ReviewResult.forgotten ||
        ReviewResult.missed => 'The answer is',
      },
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium?.copyWith(
        color: result.points == 0
            ? theme.colorScheme.error
            : theme.colorScheme.accentText,
      ),
    );
  }
}

class OptionGrid extends StatelessWidget {
  const OptionGrid({super.key, required this.options, required this.onChosen});

  final List<String> options;
  final ValueChanged<String> onChosen;

  Widget _option(String option) => OutlinedButton(
    onPressed: () => onChosen(option),
    child: Text(option, textAlign: TextAlign.center),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        for (var first = 0; first < options.length; first += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(child: _option(options[first])),
                Expanded(
                  child: first + 1 < options.length
                      ? _option(options[first + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
