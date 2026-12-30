import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_variant.dart';
import '../../core/flat_card.dart';
import '../../core/theme.dart';
import 'variant_summary.dart';

class OtherVariants extends StatelessWidget {
  const OtherVariants({
    super.key,
    required this.variants,
    required this.onAdded,
  });

  final List<WordVariant> variants;
  final ValueChanged<WordVariant> onAdded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('Also spelled this way', style: theme.sectionStyle),
        ),
        for (final variant in variants)
          FlatCard(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text(variant.lemma, style: theme.variantTitleStyle),
              subtitle: Text(
                variantSummary(variant),
                style: theme.translationStyle,
              ),
              trailing: FilledButton.tonal(
                onPressed: () => onAdded(variant),
                child: const Text('Add'),
              ),
            ),
          ),
      ],
    );
  }
}
