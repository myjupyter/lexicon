import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';
import 'package:lexicon/ui/languages/widgets/level_picker.dart';

class LanguageLevelSheet extends StatelessWidget {
  const LanguageLevelSheet({super.key, required this.language});

  final Language language;

  void _hide(BuildContext context, List<Language> studied) {
    final languages = context.read<LanguagesBloc>();
    Navigator.pop(context);
    languages.add(LanguagesChosen({...studied}..remove(language)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selection = context.watch<LanguagesBloc>().state.selection!;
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
            LevelPicker(
              level: selection.levels[language],
              onChanged: (level) => context.read<LanguagesBloc>().add(
                LanguageLevelSet(language, level),
              ),
            ),
            Text(
              'The level sets how difficult AI-generated exercises are. '
              'B1 is used when it is not set.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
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
