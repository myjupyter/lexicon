import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/language_flag.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';
import 'package:lexicon/ui/languages/widgets/language_level_sheet.dart';
import 'package:lexicon/ui/languages/widgets/language_selection_screen.dart';

class MyLanguagesScreen extends StatelessWidget {
  const MyLanguagesScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const MyLanguagesScreen());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selection = context.watch<LanguagesBloc>().state.selection!;
    return Scaffold(
      appBar: const PageAppBar(title: 'My languages'),
      body: ListView(
        children: [
          for (final language in selection.studied)
            ListTile(
              leading: LanguageFlag(language),
              title: Text(profileFor(language).endonym),
              trailing: Text(
                selection.levels[language]?.label ?? 'Set level',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.accentText,
                ),
              ),
              onTap: () => showAdaptiveModal<void>(
                context,
                showDragHandle: true,
                builder: (_) => LanguageLevelSheet(language: language),
              ),
            ),
          if (selection.studied.length < Language.studiable.length)
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Add language'),
              onTap: () => Navigator.push(
                context,
                LanguageSelectionScreen.route(selection.studied),
              ),
            ),
        ],
      ),
    );
  }
}
