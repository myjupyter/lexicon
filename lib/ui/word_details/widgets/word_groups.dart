import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/part_of_speech.dart';
import '../../../domain/models/word_group.dart';
import 'word_group_section.dart';

class WordGroups extends StatefulWidget {
  const WordGroups({
    super.key,
    required this.language,
    required this.groups,
    required this.stateTexts,
  });

  final Language language;
  final List<WordGroup> groups;
  final List<String?> stateTexts;

  @override
  State<WordGroups> createState() => _WordGroupsState();
}

class _WordGroupsState extends State<WordGroups> {
  final _toggledSenses = <(int, int)>{};

  void _toggle((int, int) sense) => setState(() {
    if (!_toggledSenses.remove(sense)) _toggledSenses.add(sense);
  });

  String _tabLabelFor(WordGroup group) {
    final label = _labelFor(group.partOfSpeech);
    final isShared =
        widget.groups
            .where((other) => other.partOfSpeech == group.partOfSpeech)
            .length >
        1;
    return isShared ? '$label ${group.transcription}' : label;
  }

  Widget _section(int groupIndex, {String? label}) => WordGroupSection(
    language: widget.language,
    group: widget.groups[groupIndex],
    label: label,
    stateText: widget.stateTexts[groupIndex],
    isToggled: (senseIndex) =>
        _toggledSenses.contains((groupIndex, senseIndex)),
    onToggle: (senseIndex) => _toggle((groupIndex, senseIndex)),
  );

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups;
    if (groups.length == 1) {
      return _section(0, label: _labelFor(groups.single.partOfSpeech));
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

  String _labelFor(PartOfSpeech partOfSpeech) => switch (partOfSpeech) {
    PartOfSpeech.noun => 'Noun',
    PartOfSpeech.verb => 'Verb',
    PartOfSpeech.adjective => 'Adjective',
    PartOfSpeech.adverb => 'Adverb',
    PartOfSpeech.pronoun => 'Pronoun',
    PartOfSpeech.preposition => 'Preposition',
    PartOfSpeech.conjunction => 'Conjunction',
    PartOfSpeech.interjection => 'Interjection',
    PartOfSpeech.determiner => 'Determiner',
    PartOfSpeech.phrasalVerb => 'Phrasal verb',
    PartOfSpeech.idiom => 'Idiom',
    PartOfSpeech.phrase => 'Phrase',
  };
}
