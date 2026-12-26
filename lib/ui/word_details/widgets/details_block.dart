import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_group.dart';
import '../../core/detail_labels.dart';
import 'example_text.dart';

class DetailsBlock extends StatelessWidget {
  const DetailsBlock({super.key, this.details, this.stateText});

  final GroupDetails? details;
  final String? stateText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final attributes = [
      for (final MapEntry(:key, :value) in (details?.attributes ?? {}).entries)
        attributeLabel(key, value) ?? value,
    ];
    final forms = details?.forms ?? const <String, WordForm>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (attributes.isNotEmpty || forms.isNotEmpty)
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (attributes.isNotEmpty)
                    Text(attributes.join(' · '), style: secondary),
                  if (forms.isNotEmpty) _FormsTable(forms),
                ],
              ),
            ),
          ),
        for (final MapEntry(:key, :value) in forms.entries)
          if (value.transcription != null || value.examples.isNotEmpty)
            _FormCard(label: formLabel(key) ?? key, form: value),
        if (stateText case final stateText?)
          Text('Forms · $stateText', style: secondary),
      ],
    );
  }
}

class _FormsTable extends StatelessWidget {
  const _FormsTable(this.forms);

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
                  formLabel(key) ?? key,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(value.text, style: theme.textTheme.bodyLarge),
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
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text(form.text, style: theme.textTheme.titleMedium),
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
