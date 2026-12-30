import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/lexicon_logo.dart';
import 'package:lexicon/ui/practice/widgets/practice_screen.dart';
import 'package:lexicon/ui/settings/widgets/settings_screen.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';

class LanguageDrawer extends StatelessWidget {
  const LanguageDrawer({super.key});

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
