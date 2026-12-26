import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_variant.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Also spelled this way',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final variant in variants)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(variant.lemma),
            subtitle: Text(variantSummary(variant)),
            trailing: FilledButton.tonal(
              onPressed: () => onAdded(variant),
              child: const Text('Add'),
            ),
          ),
      ],
    );
  }
}
