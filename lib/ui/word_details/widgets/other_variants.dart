import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/word_details/widgets/variant_summary.dart';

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
              title: Text(variant.lemma, style: theme.itemTitleStyle),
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
