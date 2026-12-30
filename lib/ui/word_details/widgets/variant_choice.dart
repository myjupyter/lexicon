import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/word_details/widgets/variant_summary.dart';

class VariantChoice extends StatefulWidget {
  const VariantChoice({
    super.key,
    required this.variants,
    required this.onConfirmed,
  });

  final List<WordVariant> variants;
  final ValueChanged<List<WordVariant>> onConfirmed;

  @override
  State<VariantChoice> createState() => _VariantChoiceState();
}

class _VariantChoiceState extends State<VariantChoice> {
  final _selected = <int>{};

  void _select(int index, bool isSelected) => setState(
    () => isSelected ? _selected.add(index) : _selected.remove(index),
  );

  void _confirm() => widget.onConfirmed([
    for (final (index, variant) in widget.variants.indexed)
      if (_selected.contains(index)) variant,
  ]);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (index, variant) in widget.variants.indexed)
          FlatCard(
            child: CheckboxListTile(
              value: _selected.contains(index),
              onChanged: (value) => _select(index, value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(
                variant.lemma,
                style: Theme.of(context).itemTitleStyle,
              ),
              subtitle: Text(
                variantSummary(variant),
                style: Theme.of(context).translationStyle,
              ),
            ),
          ),
        FilledButton(
          onPressed: _selected.isEmpty ? null : _confirm,
          child: const Text('Add selected'),
        ),
      ],
    );
  }
}
