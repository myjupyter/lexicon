import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/language.dart';
import '../../core/section_title.dart';
import '../view_models/settings_bloc.dart';
import 'ai_model_screen.dart';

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
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) => state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: [
                  const SectionTitle('Languages'),
                  ListTile(
                    leading: const Icon(Icons.school_outlined),
                    title: const Text('Studied language'),
                    subtitle: Text(
                      SettingsRepository.studiedLanguage.englishName,
                    ),
                    trailing: const Icon(Icons.lock_outline),
                  ),
                  _NativeLanguagePicker(selected: state.nativeLanguage!),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_outlined),
                    title: const Text('AI model'),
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
