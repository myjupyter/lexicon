import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language_profile.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/word.dart';
import '../../add_word/widgets/add_word_sheet.dart';
import '../../core/missing_key_dialog.dart';
import '../../from_text/widgets/from_text_screen.dart';
import '../../languages/widgets/language_drawer.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../../word_details/widgets/word_details_screen.dart';
import '../view_models/words_bloc.dart';
import 'add_button.dart';
import 'category_filter_sheet.dart';
import 'pause_banner.dart';
import 'word_search.dart';
import 'word_tile.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  Future<void> _openAiModel(BuildContext context) =>
      Navigator.push(context, AiModelScreen.route());

  Future<void> _openWord(BuildContext context, String wordId) => Navigator.push(
    context,
    WordDetailsScreen.route(wordId, context.read<WordsBloc>().language),
  );

  Future<void> _addFromText(BuildContext context) async {
    final words = context.read<WordsBloc>();
    final wasSaved = await FromTextScreen.open(context, words.language);
    if (wasSaved && !words.isClosed) words.add(const WordsViewReset());
  }

  Future<void> _addWord(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final completed = await AddWordSheet.show(
      context,
      context.read<WordsBloc>().language,
      onFromText: () => _addFromText(context),
    );
    if (completed == null || !context.mounted) return;
    context.read<WordsBloc>().add(const WordsViewReset());
    if (completed.wasAlreadySaved) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('This word is already in your dictionary.'),
        ),
      );
      await _openWord(context, completed.wordId);
    } else if (completed.needsApiKey) {
      final shouldOpenSettings = await MissingKeyDialog.show(
        context,
        savedMessage:
            'Your word is saved and will be filled once you add a key.',
      );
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
      builder: (context, state) => WordSearch(
        builder: (context, searchToggle, searchField) => Scaffold(
          appBar: AppBar(
            title: Text(profileFor(context.read<WordsBloc>().language).endonym),
            actions: [
              if (state is WordsLoaded) ...[
                searchToggle,
                IconButton(
                  tooltip: 'Filter',
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => CategoryFilterSheet.show(context),
                ),
              ],
            ],
          ),
          drawer: const LanguageDrawer(),
          body: switch (state) {
            WordsLoading() => const Center(child: CircularProgressIndicator()),
            WordsLoaded(
              :final words,
              :final filters,
              :final query,
              :final hasMore,
              :final pause,
            ) =>
              Column(
                children: [
                  if (pause != null)
                    PauseBanner(
                      reason: pause,
                      onRetry: () => context.read<WordsBloc>().add(
                        const WordsPauseRetried(),
                      ),
                      onOpenSettings: () => _openAiModel(context),
                    ),
                  ?searchField,
                  if (filters.isNotEmpty) _FilterBar(filters: filters),
                  Expanded(
                    child: words.isEmpty && !hasMore
                        ? query.isNotEmpty
                              ? const _NothingFound()
                              : filters.isEmpty
                              ? const _EmptyLibrary()
                              : _EmptyFilter(categoryCount: filters.length)
                        : _WordList(
                            key: ValueKey(query),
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
            WordsLoaded() => AddButton(
              onAdd: () => _addWord(context),
              onFromText: () => _addFromText(context),
            ),
          },
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filters});

  final List<Category> filters;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 8,
          children: [
            for (final category in filters)
              ActionChip(
                label: Text(category.label),
                onPressed: () => CategoryFilterSheet.show(context),
              ),
          ],
        ),
      ),
    );
  }
}

class _WordList extends StatelessWidget {
  const _WordList({
    super.key,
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

class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text('No matching words', textAlign: TextAlign.center),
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
