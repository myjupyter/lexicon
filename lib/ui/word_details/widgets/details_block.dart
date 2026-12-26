import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_group.dart';
import '../../core/detail_labels.dart';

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
    final forms = details?.forms ?? const <String, String>{};
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (attributes.isNotEmpty)
              Text(attributes.join(' · '), style: secondary),
            if (forms.isNotEmpty)
              Table(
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
                          child: Text(formLabel(key) ?? key, style: secondary),
                        ),
                        Text(value, style: theme.textTheme.bodyLarge),
                      ],
                    ),
                ],
              ),
            if (stateText case final stateText?)
              Text('Forms · $stateText', style: secondary),
          ],
        ),
      ),
    );
  }
}
