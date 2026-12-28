import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language_profile.dart';
import '../../../domain/models/language.dart';
import '../../core/language_flag.dart';
import '../../core/lexicon_logo.dart';
import '../../practice/widgets/practice_screen.dart';
import '../../settings/widgets/settings_screen.dart';
import '../view_models/languages_bloc.dart';
import 'my_languages_screen.dart';

class LanguageDrawer extends StatelessWidget {
  const LanguageDrawer({super.key});

  void _switchTo(BuildContext context, Language language) {
    final languages = context.read<LanguagesBloc>();
    Navigator.pop(context);
    if (language != languages.state.selection!.active) {
      languages.add(LanguageActivated(language));
    }
  }

  void _open(BuildContext context, Route<void> route) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<LanguagesBloc>().state.selection!;
    return Drawer(
      child: ListTileTheme.merge(
        shape: const StadiumBorder(),
        selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LexiconLogo(),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.fitness_center),
                        title: const Text('Practice'),
                        onTap: () => _open(
                          context,
                          PracticeScreen.route(selection.active!),
                        ),
                      ),
                      ExpansionTile(
                        leading: const Icon(Icons.school_outlined),
                        title: const Text('Languages'),
                        shape: const Border(),
                        collapsedShape: const StadiumBorder(),
                        children: [
                          for (final language in selection.studied)
                            ListTile(
                              leading: LanguageFlag(language),
                              title: Text(profileFor(language).endonym),
                              trailing: language == selection.active
                                  ? const Icon(Icons.check)
                                  : null,
                              selected: language == selection.active,
                              onTap: () => _switchTo(context, language),
                            ),
                          ListTile(
                            leading: const Icon(Icons.language),
                            title: const Text('Manage languages'),
                            onTap: () =>
                                _open(context, MyLanguagesScreen.route()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  onTap: () => _open(context, SettingsScreen.route()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
