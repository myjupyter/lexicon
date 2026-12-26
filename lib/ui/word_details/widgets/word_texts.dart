import 'package:material_ui/material_ui.dart';

import '../../../domain/models/source_context.dart';

class WordTexts extends StatelessWidget {
  const WordTexts({super.key, required this.texts});

  final List<WordContext> texts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('From your texts', style: Theme.of(context).textTheme.titleMedium),
        for (final saved in texts)
          _TextCard(saved, key: ValueKey(saved.link.id)),
      ],
    );
  }
}

class _TextCard extends StatelessWidget {
  const _TextCard(this.saved, {super.key});

  final WordContext saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text.rich(
              TextSpan(children: _spans(theme.colorScheme)),
              style: theme.textTheme.bodyLarge,
            ),
            if (saved.context.translation case final translation?)
              Text(
                translation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _spans(ColorScheme colors) {
    final text = saved.context.text;
    final highlighted = TextStyle(
      fontWeight: FontWeight.bold,
      color: colors.onPrimaryContainer,
      backgroundColor: colors.primaryContainer,
    );
    var end = 0;
    final spans = <InlineSpan>[];
    for (final span in saved.link.spans) {
      spans
        ..add(TextSpan(text: text.substring(end, span.start)))
        ..add(
          TextSpan(
            text: text.substring(span.start, span.end),
            style: highlighted,
          ),
        );
      end = span.end;
    }
    return spans..add(TextSpan(text: text.substring(end)));
  }
}
