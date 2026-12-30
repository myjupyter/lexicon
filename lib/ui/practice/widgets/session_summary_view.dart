import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/word_details/widgets/word_details_screen.dart';
import 'package:lexicon/ui/practice/view_models/session_results.dart';

typedef _Group = ({
  String label,
  IconData icon,
  Color color,
  List<SummaryWord> words,
});

class SessionSummaryView extends StatelessWidget {
  const SessionSummaryView({
    super.key,
    required this.results,
    required this.language,
  });

  static const _missed = Color(0xFFDC3C3D);
  static const _half = Color(0xFFFBB315);
  static const _well = Color(0xFF0AAC23);

  final SessionResults results;
  final Language language;

  int get _total =>
      results.full.length + results.helped.length + results.failed.length;

  List<_Group> get _groups => [
    (
      label: 'Missed',
      icon: Icons.cancel,
      color: _missed,
      words: results.failed,
    ),
    (label: 'Half', icon: Icons.contrast, color: _half, words: results.helped),
    (
      label: 'Well',
      icon: Icons.check_circle,
      color: _well,
      words: results.full,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = [
      for (final group in _groups)
        if (group.words.isNotEmpty) group,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              Text(
                _total == 0
                    ? 'Nothing to practise right now'
                    : 'Session finished',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (_total > 0)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _ShareBar(groups: groups),
                ),
              for (final group in groups) ...[
                ListTile(
                  leading: Icon(group.icon, color: group.color),
                  title: Text(
                    '${group.label} · ${group.words.length}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                for (final word in group.words)
                  ListTile(
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 56,
                      end: 16,
                    ),
                    title: Text(word.headword),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      WordDetailsScreen.route(word.wordId, language),
                    ),
                  ),
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomSafePadding(context)),
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.groups});

  final List<_Group> groups;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: [
        for (final group in groups) '${group.label}: ${group.words.length}',
      ].join(', '),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 12,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              for (final group in groups)
                Expanded(
                  flex: group.words.length,
                  child: ColoredBox(color: group.color),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
