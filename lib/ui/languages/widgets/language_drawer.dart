import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language_profile.dart';
import '../../../domain/models/language.dart';
import '../../core/language_flag.dart';
import '../../settings/widgets/settings_screen.dart';
import '../view_models/languages_bloc.dart';
import 'language_selection_screen.dart';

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
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            12,
            12 + MediaQuery.paddingOf(context).top,
            12,
            12,
          ),
          children: [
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
              ],
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Manage languages'),
              onTap: () => _open(
                context,
                LanguageSelectionScreen.route(selection.studied),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () => _open(context, SettingsScreen.route()),
            ),
          ],
        ),
      ),
    );
  }
}
