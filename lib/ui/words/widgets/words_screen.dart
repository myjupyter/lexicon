import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_entry.dart';
import '../../add_word/widgets/add_word_sheet.dart';
import '../../settings/widgets/settings_screen.dart';
import '../../word_details/widgets/word_details_screen.dart';
import '../view_models/words_bloc.dart';
import 'word_tile.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  Future<void> _openSettings(BuildContext context) async {
    final bloc = context.read<WordsBloc>();
    await Navigator.push(context, SettingsScreen.route());
    bloc.add(const WordsRequested());
  }

  Future<void> _openWord(BuildContext context, String wordId) async {
    final bloc = context.read<WordsBloc>();
    await Navigator.push(context, WordDetailsScreen.route(wordId));
    bloc.add(const WordsRequested());
  }

  Future<void> _addWord(BuildContext context, {required bool hasApiKey}) async {
    if (!hasApiKey) {
      final shouldOpenSettings = await _MissingKeyDialog.show(context);
      if (shouldOpenSettings && context.mounted) await _openSettings(context);
      return;
    }
    final bloc = context.read<WordsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final completed = await AddWordSheet.show(context);
    bloc.add(const WordsRequested());
    if (completed == null || !context.mounted) return;
    if (completed.wasAlreadySaved) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('This word is already in your dictionary.'),
        ),
      );
    }
    await _openWord(context, completed.wordId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordsBloc, WordsState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text('Lexicon'),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => _openSettings(context),
            ),
          ],
        ),
        body: switch (state) {
          WordsLoading() => const Center(child: CircularProgressIndicator()),
          WordsLoaded(words: []) => const _EmptyLibrary(),
          WordsLoaded(:final words) => _WordList(
            words: words,
            onWordTap: (entry) => _openWord(context, entry.id),
          ),
        },
        floatingActionButton: switch (state) {
          WordsLoading() => null,
          WordsLoaded(:final hasApiKey) => FloatingActionButton(
            tooltip: 'Add word',
            onPressed: () => _addWord(context, hasApiKey: hasApiKey),
            child: const Icon(Icons.add),
          ),
        },
      ),
    );
  }
}

class _WordList extends StatelessWidget {
  const _WordList({required this.words, required this.onWordTap});

  static const _spaceForAddButton = 88.0;

  final List<WordEntry> words;
  final ValueChanged<WordEntry> onWordTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: _spaceForAddButton),
      itemCount: words.length,
      itemBuilder: (context, index) =>
          WordTile(entry: words[index], onTap: () => onWordTap(words[index])),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            Text('No words yet', style: theme.textTheme.titleMedium),
            const Text(
              'Tap + to add your first word.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingKeyDialog extends StatelessWidget {
  const _MissingKeyDialog();

  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => const _MissingKeyDialog(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a Gemini API key'),
      content: const Text(
        'Lexicon uses your own Gemini API key to explain words. '
        'Add it in settings first.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Open settings'),
        ),
      ],
    );
  }
}
