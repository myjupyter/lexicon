import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_variant.dart';
import 'variant_summary.dart';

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
          CheckboxListTile(
            value: _selected.contains(index),
            onChanged: (value) => _select(index, value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(variant.lemma),
            subtitle: Text(variantSummary(variant)),
          ),
        FilledButton(
          onPressed: _selected.isEmpty ? null : _confirm,
          child: const Text('Add selected'),
        ),
      ],
    );
  }
}
