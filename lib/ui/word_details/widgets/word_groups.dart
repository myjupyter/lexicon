import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/ui/core/word_labels.dart';
import 'package:lexicon/ui/word_details/widgets/word_group_section.dart';

class WordGroups extends StatefulWidget {
  const WordGroups({
    super.key,
    required this.language,
    required this.hasTranslations,
    required this.groups,
    required this.metSenses,
    required this.onToggleLearning,
    required this.stateTexts,
    required this.detailsStateTexts,
    required this.onConjugate,
  });

  final Language language;
  final bool hasTranslations;
  final List<WordGroup> groups;
  final Set<String> metSenses;
  final ValueChanged<WordSense> onToggleLearning;
  final List<String?> stateTexts;
  final List<String?> detailsStateTexts;
  final ValueChanged<int> onConjugate;

  @override
  State<WordGroups> createState() => _WordGroupsState();
}

class _WordGroupsState extends State<WordGroups> {
  final _toggledSenses = <(int, int)>{};
  bool _showsDetails = false;

  void _toggle((int, int) sense) => setState(() {
    if (!_toggledSenses.remove(sense)) _toggledSenses.add(sense);
  });

  String _tabLabelFor(WordGroup group) {
    final label = group.partOfSpeech.label;
    final samePart = widget.groups.where(
      (other) => other.partOfSpeech == group.partOfSpeech,
    );
    if (samePart.length == 1) return label;
    final spoken = '$label ${group.transcription}';
    final sameSound = samePart.where(
      (other) => other.transcription == group.transcription,
    );
    if (sameSound.length == 1) return spoken;
    final genders = {for (final other in sameSound) other.gender};
    final mark = genders.length == sameSound.length
        ? group.gender?.label ?? group.hint
        : group.hint;
    return mark == null ? spoken : '$spoken · $mark';
  }

  Widget _section(int groupIndex, {String? label}) => WordGroupSection(
    language: widget.language,
    group: widget.groups[groupIndex],
    label: label,
    stateText: widget.stateTexts[groupIndex],
    detailsStateText: widget.detailsStateTexts[groupIndex],
    onConjugate: () => widget.onConjugate(groupIndex),
    isToggled: (senseIndex) =>
        _toggledSenses.contains((groupIndex, senseIndex)),
    onToggle: (senseIndex) => _toggle((groupIndex, senseIndex)),
    isMet: (senseIndex) => widget.metSenses.contains(
      widget.groups[groupIndex].senses![senseIndex].id,
    ),
    onToggleLearning: widget.onToggleLearning,
    hasTranslations: widget.hasTranslations,
    showsDetails: _showsDetails,
    onViewChanged: (showsDetails) =>
        setState(() => _showsDetails = showsDetails),
  );

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups;
    if (groups.length == 1) {
      return _section(0, label: groups.single.partOfSpeech.label);
    }
    return DefaultTabController(
      length: groups.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelPadding: const EdgeInsets.symmetric(horizontal: 20),
            tabs: [for (final group in groups) Tab(text: _tabLabelFor(group))],
          ),
          Builder(
            builder: (context) {
              final controller = DefaultTabController.of(context);
              return ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _section(controller.index),
              );
            },
          ),
        ],
      ),
    );
  }
}
