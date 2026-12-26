import 'package:material_ui/material_ui.dart';

import '../../../domain/models/details_spec.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/language_profile.dart';
import '../../../domain/models/word_group.dart';
import '../../core/word_labels.dart';
import 'details_block.dart';
import 'sense_card.dart';

class WordGroupSection extends StatelessWidget {
  const WordGroupSection({
    super.key,
    required this.language,
    required this.group,
    required this.isToggled,
    required this.onToggle,
    required this.isMet,
    required this.hasTranslations,
    required this.showsDetails,
    required this.onViewChanged,
    this.label,
    this.stateText,
    this.detailsStateText,
    required this.onConjugate,
  });

  final Language language;
  final WordGroup group;
  final bool Function(int senseIndex) isToggled;
  final ValueChanged<int> onToggle;
  final bool Function(int senseIndex) isMet;
  final bool hasTranslations;
  final bool showsDetails;
  final ValueChanged<bool> onViewChanged;
  final String? label;
  final String? stateText;
  final String? detailsStateText;
  final VoidCallback onConjugate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryColor = theme.colorScheme.onSurfaceVariant;
    final senses = group.senses ?? const <WordSense>[];
    final spec =
        profileFor(language).detailsFor(group.partOfSpeech) ??
        const DetailsSpec();
    final isConjugable = conjugationFor(language, group) != null;
    final hasDetails =
        !isConjugable && (group.details != null || detailsStateText != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            if (label case final label?)
              Text(label, style: theme.textTheme.titleMedium),
            Flexible(
              child: _Transcription(
                group.transcription,
                accentLabel: profileFor(language).accentLabel,
              ),
            ),
            if (group.gender case final gender?)
              Text(
                gender.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: secondaryColor,
                ),
              ),
          ],
        ),
        if (isConjugable)
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.tonalIcon(
                onPressed: onConjugate,
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Conjugation'),
              ),
              Text(
                spec.attributeSummary(group.details!.attributes).join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: secondaryColor,
                ),
              ),
            ],
          ),
        if (hasDetails)
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(hasTranslations ? 'Translations' : 'Meanings'),
              ),
              const ButtonSegment(value: true, label: Text('Details')),
            ],
            selected: {showsDetails},
            onSelectionChanged: (selection) => onViewChanged(selection.single),
          ),
        if (hasDetails && showsDetails)
          DetailsBlock(
            spec: spec,
            details: group.details,
            stateText: detailsStateText,
          )
        else ...[
          for (final (index, sense) in senses.indexed)
            SenseCard(
              sense: sense,
              isExpanded: (senses.length == 1) != isToggled(index),
              onToggle: () => onToggle(index),
              isMet: isMet(index),
            ),
          if (stateText case final stateText?)
            Text(
              stateText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: secondaryColor,
              ),
            ),
        ],
      ],
    );
  }
}

class _Transcription extends StatelessWidget {
  const _Transcription(this.text, {required this.accentLabel});

  final String text;
  final String accentLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Badge(
          label: Text(accentLabel),
          backgroundColor: theme.colorScheme.secondaryContainer,
          textColor: theme.colorScheme.onSecondaryContainer,
        ),
        Flexible(child: Text(text, style: theme.textTheme.titleMedium)),
      ],
    );
  }
}
