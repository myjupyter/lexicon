import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/language.dart';
import '../view_models/settings_bloc.dart';
import 'api_key_dialog.dart';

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
                  const _SectionTitle('Languages'),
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
                  const _SectionTitle('Gemini API key'),
                  _ApiKeyTile(maskedApiKey: state.maskedApiKey),
                  const _KeyGuideLink(),
                  const _FreeTierNotice(),
                ],
              ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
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

class _ApiKeyTile extends StatelessWidget {
  const _ApiKeyTile({required this.maskedApiKey});

  final String? maskedApiKey;

  @override
  Widget build(BuildContext context) {
    final maskedApiKey = this.maskedApiKey;
    return ListTile(
      leading: const Icon(Icons.key),
      title: Text(maskedApiKey ?? 'Not set'),
      subtitle: Text(maskedApiKey == null ? 'Tap to add a key' : 'Verified'),
      trailing: Icon(maskedApiKey == null ? Icons.add : Icons.edit_outlined),
      onTap: () => ApiKeyDialog.show(context),
    );
  }
}

class _KeyGuideLink extends StatelessWidget {
  const _KeyGuideLink();

  static final _guideUri = Uri.https(
    'ai.google.dev',
    '/gemini-api/docs/api-key',
  );

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.help_outline),
      title: const Text('How to get a key'),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => launchUrl(_guideUri, mode: LaunchMode.externalApplication),
    );
  }
}

class _FreeTierNotice extends StatelessWidget {
  const _FreeTierNotice();

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: Icon(Icons.info_outline),
      subtitle: Text(
        'On the free tier, Google may use your requests to improve its models.',
      ),
    );
  }
}
