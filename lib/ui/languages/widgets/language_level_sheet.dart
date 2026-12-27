import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/language_level.dart';
import '../../../domain/models/language_profile.dart';
import '../view_models/languages_bloc.dart';

class LanguageLevelSheet extends StatelessWidget {
  const LanguageLevelSheet({super.key, required this.language});

  final Language language;

  String _description(LanguageLevel base) => switch (base) {
    LanguageLevel.a1 => 'You understand and use very simple phrases.',
    LanguageLevel.a2 => 'You manage short exchanges on familiar topics.',
    LanguageLevel.b1 => 'You handle everyday situations and simple texts.',
    LanguageLevel.b2 => 'You talk with ease and follow complex texts.',
    LanguageLevel.c1 => 'You express yourself fluently and precisely.',
    _ => 'You understand practically everything you hear or read.',
  };

  String _plusMeaning(LanguageLevel? level) {
    final plus = level?.plus;
    if (plus == null) return 'Above a level, not yet at the next';
    final next = LanguageLevel.values[plus.index + 1];
    return 'Above ${plus.base.label}, not yet ${next.label}';
  }

  void _setLevel(BuildContext context, LanguageLevel? level) =>
      context.read<LanguagesBloc>().add(LanguageLevelSet(language, level));

  void _hide(BuildContext context, List<Language> studied) {
    final languages = context.read<LanguagesBloc>();
    Navigator.pop(context);
    languages.add(LanguagesChosen({...studied}..remove(language)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selection = context.watch<LanguagesBloc>().state.selection!;
    final level = selection.levels[language];
    final isPlus = level?.isPlus ?? false;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              profileFor(language).endonym,
              style: theme.textTheme.titleLarge,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final base in LanguageLevel.bases)
                  ChoiceChip(
                    label: Text(base.label),
                    selected: level?.base == base,
                    onSelected: (selected) => _setLevel(
                      context,
                      selected ? (isPlus ? base.plus ?? base : base) : null,
                    ),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Plus'),
              subtitle: Text(_plusMeaning(level)),
              value: isPlus,
              onChanged: level?.plus == null
                  ? null
                  : (on) => _setLevel(context, on ? level!.plus : level!.base),
            ),
            if (level != null) Text(_description(level.base)),
            TextButton.icon(
              icon: const Icon(Icons.visibility_off_outlined),
              label: const Text('Hide language'),
              onPressed: selection.studied.length > 1
                  ? () => _hide(context, selection.studied)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
