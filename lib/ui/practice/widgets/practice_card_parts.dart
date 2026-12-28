import 'package:material_ui/material_ui.dart';

import '../../../domain/models/practice.dart';
import '../../core/theme.dart';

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
              16 + MediaQuery.paddingOf(context).bottom,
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
        ReviewResult.revealed || ReviewResult.forgotten => 'The answer is',
      },
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium?.copyWith(
        color: result.scoreHalves == 0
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
