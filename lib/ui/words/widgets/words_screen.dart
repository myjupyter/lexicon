import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../add_word/widgets/add_word_sheet.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../../settings/widgets/settings_screen.dart';
import '../../word_details/widgets/word_details_screen.dart';
import '../view_models/words_bloc.dart';
import 'category_filter_sheet.dart';
import 'pause_banner.dart';
import 'word_tile.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  Future<void> _openSettings(BuildContext context) =>
      Navigator.push(context, SettingsScreen.route());

  Future<void> _openAiModel(BuildContext context) =>
      Navigator.push(context, AiModelScreen.route());

  Future<void> _openWord(BuildContext context, String wordId) => Navigator.push(
    context,
    WordDetailsScreen.route(wordId, context.read<WordsBloc>().language),
  );

  Future<void> _addWord(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final completed = await AddWordSheet.show(context);
    if (completed == null || !context.mounted) return;
    context.read<WordsBloc>().add(const WordsFilterCleared());
    if (completed.wasAlreadySaved) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('This word is already in your dictionary.'),
        ),
      );
      await _openWord(context, completed.wordId);
    } else if (completed.needsApiKey) {
      final shouldOpenSettings = await _MissingKeyDialog.show(context);
      if (shouldOpenSettings && context.mounted) await _openAiModel(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WordsBloc, WordsState>(
      listenWhen: (previous, current) =>
          current is WordsLoaded &&
          current.duplicate != null &&
          (previous is! WordsLoaded || previous.duplicate != current.duplicate),
      listener: (context, state) {
        final lemma = (state as WordsLoaded).duplicate!.lemma;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('“$lemma” is already in your dictionary.')),
        );
      },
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
          WordsLoaded(
            :final words,
            :final filters,
            :final hasMore,
            :final pause,
          ) =>
            Column(
              children: [
                if (pause != null)
                  PauseBanner(
                    reason: pause,
                    onRetry: () => context.read<WordQueue>().resume(),
                    onOpenSettings: () => _openAiModel(context),
                  ),
                _FilterBar(filters: filters),
                Expanded(
                  child: words.isEmpty && !hasMore
                      ? filters.isEmpty
                            ? const _EmptyLibrary()
                            : _EmptyFilter(categoryCount: filters.length)
                      : _WordList(
                          words: words,
                          hasMore: hasMore,
                          onWordTap: (saved) =>
                              _openWord(context, saved.word.id),
                        ),
                ),
              ],
            ),
        },
        floatingActionButton: switch (state) {
          WordsLoading() => null,
          WordsLoaded() => FloatingActionButton(
            tooltip: 'Add word',
            onPressed: () => _addWord(context),
            child: const Icon(Icons.add),
          ),
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filters});

  final List<Category> filters;

  @override
  Widget build(BuildContext context) {
    void openFilter() => CategoryFilterSheet.show(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.filter_list),
              label: Text(filters.isEmpty ? 'All words' : 'Filter'),
              tooltip: 'Filter',
              onPressed: openFilter,
            ),
            for (final category in filters)
              ActionChip(label: Text(category.label), onPressed: openFilter),
          ],
        ),
      ),
    );
  }
}

class _WordList extends StatelessWidget {
  const _WordList({
    required this.words,
    required this.hasMore,
    required this.onWordTap,
  });

  static const _spaceForAddButton = 88.0;

  final List<SavedWord> words;
  final bool hasMore;
  final ValueChanged<SavedWord> onWordTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: _spaceForAddButton),
      itemCount: words.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) => index == words.length
          ? _NextPageLoader(key: ValueKey(words.length))
          : WordTile(saved: words[index], onTap: () => onWordTap(words[index])),
    );
  }
}

class _NextPageLoader extends StatefulWidget {
  const _NextPageLoader({super.key});

  @override
  State<_NextPageLoader> createState() => _NextPageLoaderState();
}

class _NextPageLoaderState extends State<_NextPageLoader> {
  @override
  void initState() {
    super.initState();
    context.read<WordsBloc>().add(const WordsNextPageRequested());
  }

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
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

class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.categoryCount});

  final int categoryCount;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          categoryCount == 1
              ? 'No words in this category yet.'
              : 'No words in these categories yet.',
          textAlign: TextAlign.center,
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
        'Your word is saved and will be filled once you add a key.',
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
