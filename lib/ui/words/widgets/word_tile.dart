import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word.dart';
import '../../../domain/models/word_group.dart';

class WordTile extends StatelessWidget {
  const WordTile({super.key, required this.saved, required this.onTap});

  static const _previewedSenses = 2;

  final SavedWord saved;
  final VoidCallback onTap;

  String? get _preview {
    final senses = saved.word.groups
        .expand((group) => group.senses ?? const <WordSense>[])
        .take(_previewedSenses)
        .toList();
    if (senses.isEmpty) return null;
    final translations = senses.expand((sense) => sense.translations).toSet();
    return translations.isEmpty
        ? senses.first.meaning
        : translations.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final word = saved.word;
    final preview = _preview;
    return ListTile(
      title: Text.rich(
        TextSpan(
          text: word.headword,
          children: [
            if (word.groups.firstOrNull case final group?)
              TextSpan(
                text: '  ${group.transcription}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      subtitle: preview == null
          ? null
          : Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: onTap,
    );
  }
}
