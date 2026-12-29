import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../add_word/view_models/add_word_bloc.dart';
import '../../add_word/widgets/add_word_window.dart';
import '../../core/missing_key_dialog.dart';
import '../../from_text/view_models/from_text_bloc.dart';
import '../../languages/widgets/language_drawer.dart';
import '../../languages/widgets/language_switcher.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../../word_details/widgets/word_details_screen.dart';
import '../view_models/words_bloc.dart';
import 'add_button.dart';
import 'category_chips.dart';
import 'category_filter_window.dart';
import 'empty_words.dart';
import 'pause_banner.dart';
import 'word_list.dart';
import 'word_search.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  Future<void> _openAiModel(BuildContext context) =>
      Navigator.push(context, AiModelScreen.route());

  Future<void> _openWord(BuildContext context, String wordId) => Navigator.push(
    context,
    WordDetailsScreen.route(wordId, context.read<WordsBloc>().language),
  );

  Future<void> _openAddWindow(
    BuildContext context, {
    AddWordStep step = AddWordStep.word,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await AddWordWindow.show(
      context,
      context.read<WordsBloc>().language,
      step: step,
    );
    if (result == null || !context.mounted) return;
    context.read<WordsBloc>().add(const WordsViewReset());
    switch (result) {
      case AddWordCompleted(wasAlreadySaved: true, :final wordId):
        messenger.showSnackBar(
          const SnackBar(
            content: Text('This word is already in your dictionary.'),
          ),
        );
        await _openWord(context, wordId);
      case AddWordCompleted(needsApiKey: true):
        await _offerApiKey(
          context,
          'Your word is saved and will be filled once you add a key.',
        );
      case FromTextSaved(needsApiKey: true):
        await _offerApiKey(
          context,
          'Your words are saved and will be filled once you add a key.',
        );
    }
  }

  Future<void> _offerApiKey(BuildContext context, String savedMessage) async {
    final shouldOpenSettings = await MissingKeyDialog.show(
      context,
      savedMessage: savedMessage,
    );
    if (shouldOpenSettings && context.mounted) await _openAiModel(context);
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
        title: const LanguageSwitcher(),
        isEnabled: state is WordsLoaded,
        builder: (context, appBar) => Scaffold(
          appBar: appBar,
          drawer: const LanguageDrawer(),
          body: switch (state) {
            WordsLoading() => const Center(child: CircularProgressIndicator()),
            WordsLoaded(
              :final words,
              :final tags,
              :final filters,
              :final matchEvery,
              :final query,
              :final hasMore,
              :final totalCount,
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
                  CategoryChips(
                    tags: tags,
                    chosen: filters,
                    matchEvery: matchEvery,
                    onOpenCategories: () => CategoryFilterWindow.show(context),
                  ),
                  Expanded(
                    child: words.isEmpty && !hasMore
                        ? query.isNotEmpty
                              ? const _NothingFound()
                              : totalCount == 0 || filters.isEmpty
                              ? const EmptyWords.library()
                              : matchEvery && filters.length > 1
                              ? EmptyWords.everyTag(
                                  tagNames: [
                                    for (final tag in filters) tag.name,
                                  ],
                                  onShowAny: () =>
                                      context.read<WordsBloc>().add(
                                        const WordsMatchModeChanged(
                                          matchEvery: false,
                                        ),
                                      ),
                                )
                              : EmptyWords.categories(
                                  categoryCount: filters.length,
                                  onShowAll: () => context
                                      .read<WordsBloc>()
                                      .add(const WordsAllShown()),
                                )
                        : WordList(
                            key: ValueKey(query),
                            query: query,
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
              onAdd: () => _openAddWindow(context),
              onFromText: () =>
                  _openAddWindow(context, step: AddWordStep.fromText),
            ),
          },
        ),
      ),
    );
  }
}

class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(
              'No words found',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Try another word or category.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
