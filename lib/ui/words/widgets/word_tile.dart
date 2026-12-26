import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_entry.dart';

class WordTile extends StatelessWidget {
  const WordTile({super.key, required this.entry, required this.onTap});

  static const _previewedSenses = 2;

  final WordEntry entry;
  final VoidCallback onTap;

  String get _preview {
    final translations = entry.senses
        .take(_previewedSenses)
        .expand((sense) => sense.translations)
        .toSet();
    return translations.isEmpty
        ? entry.senses.first.meaning
        : translations.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      title: Text.rich(
        TextSpan(
          text: entry.lemma,
          children: [
            TextSpan(
              text: '  ${entry.transcription}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      subtitle: Text(_preview, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: onTap,
    );
  }
}
