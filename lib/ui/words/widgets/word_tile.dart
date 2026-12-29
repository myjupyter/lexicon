import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/word.dart';
import '../../../domain/models/word_group.dart';
import '../../../utils/search_key.dart';
import '../../core/run_state_text.dart';
import '../../core/theme.dart';

class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.saved,
    required this.onTap,
    this.query = '',
  });

  static const _previewedSenses = 2;
  static const _radius = 12.0;

  final SavedWord saved;
  final VoidCallback onTap;
  final String query;

  List<TextSpan> _highlighted(String text, Color highlight) {
    final spans = <TextSpan>[];
    var shown = 0;
    for (final match in findMatches(text, query)) {
      spans.add(TextSpan(text: text.substring(shown, match.start)));
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: TextStyle(backgroundColor: highlight),
        ),
      );
      shown = match.end;
    }
    return spans..add(TextSpan(text: text.substring(shown)));
  }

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
    final highlight = theme.colorScheme.searchHighlight;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    ..._highlighted(word.headword, highlight),
                    if (word.groups.firstOrNull case final group?)
                      TextSpan(text: '  ${group.transcription}', style: muted),
                  ],
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (preview != null)
                Text.rich(
                  TextSpan(children: _highlighted(preview, highlight)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              if (!saved.isFinished)
                _StateMark(run: saved.run!, language: word.studiedLanguage),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateMark extends StatelessWidget {
  const _StateMark({required this.run, required this.language});

  final PipelineRun run;
  final Language language;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (run.status) {
      PipelineStatus.failed => (Icons.error_outline, colors.error),
      PipelineStatus.needsInput => (Icons.help_outline, colors.error),
      PipelineStatus.running => (Icons.autorenew, colors.accentText),
      PipelineStatus.pending ||
      PipelineStatus.done => (Icons.schedule, colors.onSurfaceVariant),
    };
    return Row(
      spacing: 4,
      children: [
        Icon(icon, size: 16, color: color),
        Flexible(
          child: Text(
            runStateText(run, language),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color),
          ),
        ),
      ],
    );
  }
}
