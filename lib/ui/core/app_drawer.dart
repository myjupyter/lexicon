import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/lexicon_logo.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';
import 'package:lexicon/ui/practice/widgets/practice_screen.dart';
import 'package:lexicon/ui/settings/widgets/settings_screen.dart';

/// A screen that the drawer leads to and opens over.
enum AppSection { dictionary, practice }

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.current});

  final AppSection current;

  void _open(BuildContext context, Route<void> route) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(route);
  }

  /// The word list is the first route, so every other section lies right
  /// on top of it.
  void _show(BuildContext context, AppSection section) {
    final navigator = Navigator.of(context)..pop();
    if (section == current) return;
    navigator.popUntil((route) => route.isFirst);
    if (section == AppSection.practice) {
      final selection = context.read<LanguagesBloc>().state.selection!;
      navigator.push(PracticeScreen.route(selection.active!));
    }
  }

  @override
  Widget build(BuildContext context) {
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
                        leading: const Icon(Icons.menu_book_outlined),
                        title: const Text('Dictionary'),
                        selected: current == AppSection.dictionary,
                        onTap: () => _show(context, AppSection.dictionary),
                      ),
                      ListTile(
                        leading: const Icon(Icons.fitness_center),
                        title: const Text('Practice'),
                        selected: current == AppSection.practice,
                        onTap: () => _show(context, AppSection.practice),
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
