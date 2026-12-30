import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/ui/core/word_labels.dart';

String variantSummary(WordVariant variant) {
  final parts = [
    for (final group in variant.groups)
      switch (group.gender) {
        final gender? => '${group.partOfSpeech.label} (${gender.label})',
        null => group.partOfSpeech.label,
      },
  ];
  return '${variant.hint}\n${parts.toSet().join(' · ')}';
}
