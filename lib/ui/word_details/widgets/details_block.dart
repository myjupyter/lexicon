import 'package:material_ui/material_ui.dart';

import '../../../domain/models/details_spec.dart';
import '../../../domain/models/word_group.dart';
import '../../core/flat_card.dart';
import '../../core/theme.dart';
import 'example_text.dart';

class DetailsBlock extends StatelessWidget {
  const DetailsBlock({
    super.key,
    required this.spec,
    this.details,
    this.stateText,
  });

  final DetailsSpec spec;
  final GroupDetails? details;
  final String? stateText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final attributes = spec.attributeSummary(details?.attributes ?? const {});
    final forms = details?.forms ?? const <String, WordForm>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (attributes.isNotEmpty || forms.isNotEmpty)
          Card.outlined(
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: flatCardRadius,
              side: BorderSide(color: theme.colorScheme.outline),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (attributes.isNotEmpty)
                    Text(attributes.join(' · '), style: secondary),
                  if (forms.isNotEmpty) _FormsTable(spec, forms),
                ],
              ),
            ),
          ),
        for (final MapEntry(:key, :value) in forms.entries)
          if (value.transcription != null || value.examples.isNotEmpty)
            _FormCard(label: spec.formLabel(key), form: value),
        if (stateText case final stateText?)
          Text('Forms · $stateText', style: secondary),
      ],
    );
  }
}

class _FormsTable extends StatelessWidget {
  const _FormsTable(this.spec, this.forms);

  final DetailsSpec spec;
  final Map<String, WordForm> forms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth()},
      defaultColumnWidth: const FlexColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        for (final MapEntry(:key, :value) in forms.entries)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 4),
                child: Text(
                  spec.formLabel(key),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                value.text,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.label, required this.form});

  final String label;
  final WordForm form;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FlatCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.accentText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  form.text,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (form.transcription case final transcription?)
                  Text(
                    transcription,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            for (final example in form.examples) ExampleText(example),
          ],
        ),
      ),
    );
  }
}
