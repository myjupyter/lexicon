import 'package:material_ui/material_ui.dart';

import '../../../domain/models/conjugation.dart';
import '../../../domain/models/word_group.dart';
import '../../core/flat_card.dart';
import '../../core/page_column.dart';
import '../../core/theme.dart';

class TenseTabs extends StatefulWidget {
  const TenseTabs({super.key, required this.lemma, required this.tenses});

  final String lemma;
  final List<Tense> tenses;

  @override
  State<TenseTabs> createState() => _TenseTabsState();
}

class _TenseTabsState extends State<TenseTabs> {
  final _selectedGroups = <String, String>{};

  @override
  Widget build(BuildContext context) {
    final tabs = {for (final tense in widget.tenses) tense.tab};
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageColumn(
            child: Text(widget.lemma, style: Theme.of(context).headwordStyle),
          ),
          const SizedBox(height: 8),
          PageColumn(
            child: TabBar(
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              tabs: [for (final tab in tabs) Tab(text: tab)],
            ),
          ),
          Expanded(
            child: TabBarView(children: [for (final tab in tabs) _page(tab)]),
          ),
        ],
      ),
    );
  }

  Widget _page(String tab) {
    final tenses = widget.tenses.where((tense) => tense.tab == tab);
    final groups = {for (final tense in tenses) tense.group};
    final selected = _selectedGroups[tab] ?? groups.first;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: 12,
        bottom: 16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: PageColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (groups.length > 1)
              Wrap(
                spacing: 8,
                children: [
                  for (final group in groups)
                    _AspectChip(
                      group,
                      isSelected: group == selected,
                      onSelected: () =>
                          setState(() => _selectedGroups[tab] = group),
                    ),
                ],
              ),
            _TenseTable([
              for (final tense in tenses)
                if (tense.group == selected) tense,
            ]),
          ],
        ),
      ),
    );
  }
}

class _AspectChip extends StatelessWidget {
  const _AspectChip(
    this.label, {
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ChoiceChip(
      label: Text(label),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: isSelected ? colors.onPrimary : colors.onSurface,
        fontWeight: FontWeight.w800,
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: colors.primary,
      backgroundColor: Colors.transparent,
      checkmarkColor: colors.onPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      side: BorderSide(color: isSelected ? colors.primary : colors.outline),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    );
  }
}

class _TenseTable extends StatelessWidget {
  const _TenseTable(this.tenses);

  static const _absent = WordForm(text: '—');

  final List<Tense> tenses;

  bool get _isCompact => tenses.length > 2;

  EdgeInsets get _cellPadding =>
      EdgeInsets.symmetric(horizontal: _isCompact ? 6 : 12, vertical: 10);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = [
      for (var person = 0; person < tenses.first.cells.length; person++)
        if (tenses.any((tense) => tense.cells[person].text.isNotEmpty)) person,
    ];
    return FlatCard(
      child: Table(
        columnWidths: {
          0: _isCompact
              ? const IntrinsicColumnWidth()
              : const MaxColumnWidth(
                  FixedColumnWidth(64),
                  IntrinsicColumnWidth(),
                ),
        },
        defaultColumnWidth: _isCompact
            ? const IntrinsicColumnWidth(flex: 1)
            : const FlexColumnWidth(),
        border: TableBorder(
          horizontalInside: BorderSide(color: theme.colorScheme.outline),
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
            ),
            children: [
              const SizedBox.shrink(),
              for (final tense in tenses)
                _cell(
                  tense.name,
                  theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          for (final person in rows)
            TableRow(
              children: [
                _cell(
                  tenses.first.persons[person],
                  theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                for (final tense in tenses)
                  _form(
                    tense.cells[person].text.isEmpty
                        ? _absent
                        : tense.cells[person],
                    theme,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(String text, TextStyle? style) => Padding(
    padding: _cellPadding,
    child: Text(text, style: style),
  );

  Widget _form(WordForm form, ThemeData theme) => Padding(
    padding: _cellPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          form.text,
          style:
              (_isCompact
                      ? theme.textTheme.bodyMedium
                      : theme.textTheme.bodyLarge)
                  ?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (form.transcription case final transcription?)
          Text(
            transcription,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    ),
  );
}
