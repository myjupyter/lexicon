import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/theme_preference.dart';
import 'package:lexicon/ui/app/view_models/theme_bloc.dart';
import 'package:lexicon/ui/auth/widgets/account_section.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/section_title.dart';
import 'package:lexicon/ui/settings/view_models/settings_bloc.dart';
import 'package:lexicon/ui/settings/widgets/ai_model_screen.dart';
import 'package:lexicon/ui/settings/widgets/provider_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) =>
          SettingsBloc(context.read<SettingsRepository>())
            ..add(const SettingsOpened()),
      child: const SettingsScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageAppBar(title: 'Settings'),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) => state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: [
                  const AccountSection(),
                  const SectionTitle('Languages'),
                  _NativeLanguagePicker(selected: state.nativeLanguage!),
                  const SectionTitle('Appearance'),
                  const _ThemePicker(),
                  const Divider(),
                  ListTile(
                    leading: ProviderLogo(state.provider!),
                    title: const Text('AI model'),
                    subtitle: Text(state.provider!.name),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, AiModelScreen.route()),
                  ),
                ],
              ),
      ),
    );
  }
}

class _NativeLanguagePicker extends StatelessWidget {
  const _NativeLanguagePicker({required this.selected});

  final Language selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.translate),
      title: const Text('Native language'),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SegmentedButton<Language>(
          segments: [
            for (final language in [Language.ru, Language.en])
              ButtonSegment(value: language, label: Text(language.englishName)),
          ],
          selected: {selected},
          onSelectionChanged: (selection) => context.read<SettingsBloc>().add(
            NativeLanguageSelected(selection.single),
          ),
        ),
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<ThemeBloc>().state;
    return ListTile(
      leading: const Icon(Icons.brightness_6_outlined),
      title: const Text('Theme'),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SegmentedButton<ThemePreference>(
          segments: const [
            ButtonSegment(value: ThemePreference.system, label: Text('System')),
            ButtonSegment(value: ThemePreference.light, label: Text('Light')),
            ButtonSegment(value: ThemePreference.dark, label: Text('Dark')),
          ],
          selected: {selected},
          onSelectionChanged: (selection) =>
              context.read<ThemeBloc>().add(ThemeSelected(selection.single)),
        ),
      ),
    );
  }
}
