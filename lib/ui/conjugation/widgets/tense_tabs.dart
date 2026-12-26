import 'package:material_ui/material_ui.dart';

import '../../../domain/models/conjugation.dart';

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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              widget.lemma,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          TabBar(
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            tabs: [for (final tab in tabs) Tab(text: tab)],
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
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (groups.length > 1)
            Wrap(
              spacing: 8,
              children: [
                for (final group in groups)
                  ChoiceChip(
                    label: Text(group),
                    selected: group == selected,
                    onSelected: (_) =>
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
    );
  }
}

class _TenseTable extends StatelessWidget {
  const _TenseTable(this.tenses);

  static const _absent = '—';

  final List<Tense> tenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = [
      for (var person = 0; person < tenses.first.cells.length; person++)
        if (tenses.any((tense) => tense.cells[person].isNotEmpty)) person,
    ];
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder.symmetric(
          inside: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
            ),
            children: [
              for (final tense in tenses)
                _cell(
                  tense.name,
                  theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
            ],
          ),
          for (final person in rows)
            TableRow(
              children: [
                for (final tense in tenses)
                  _cell(
                    tense.cells[person].isEmpty ? _absent : tense.cells[person],
                    theme.textTheme.bodyLarge,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(String text, TextStyle? style) => Padding(
    padding: const EdgeInsets.all(10),
    child: Text(text, style: style),
  );
}
