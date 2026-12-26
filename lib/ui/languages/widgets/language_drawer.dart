import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language_selection.dart';
import '../../core/language_labels.dart';
import '../../core/section_title.dart';
import '../../settings/widgets/settings_screen.dart';
import '../view_models/languages_bloc.dart';
import 'language_selection_screen.dart';

class LanguageDrawer extends StatelessWidget {
  const LanguageDrawer({super.key});

  void _select(BuildContext context, LanguageSelection selection, int index) {
    final languages = context.read<LanguagesBloc>();
    final navigator = Navigator.of(context);
    navigator.pop();
    final studied = selection.studied;
    if (index < studied.length) {
      if (studied[index] != selection.active) {
        languages.add(LanguageActivated(studied[index]));
      }
    } else if (index == studied.length) {
      navigator.push(LanguageSelectionScreen.route(studied));
    } else {
      navigator.push(SettingsScreen.route());
    }
  }

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<LanguagesBloc>().state.selection!;
    return NavigationDrawer(
      selectedIndex: selection.studied.indexOf(selection.active!),
      onDestinationSelected: (index) => _select(context, selection, index),
      children: [
        const SectionTitle('Languages'),
        for (final language in selection.studied)
          NavigationDrawerDestination(
            icon: Text(language.flag),
            label: Text(language.endonym),
          ),
        const Divider(),
        const NavigationDrawerDestination(
          icon: Icon(Icons.language),
          label: Text('Manage languages'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.settings_outlined),
          label: Text('Settings'),
        ),
      ],
    );
  }
}
