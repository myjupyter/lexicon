import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/add_word/view_models/add_word_bloc.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_window.dart';
import 'package:lexicon/ui/core/app_drawer.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/ai_setup_dialog.dart';
import 'package:lexicon/ui/from_text/view_models/from_text_bloc.dart';
import 'package:lexicon/ui/languages/widgets/language_switcher.dart';
import 'package:lexicon/ui/settings/widgets/ai_model_screen.dart';
import 'package:lexicon/ui/word_details/widgets/word_details_screen.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:lexicon/ui/words/widgets/category_chips.dart';
import 'package:lexicon/ui/words/widgets/category_filter_window.dart';
import 'package:lexicon/ui/words/widgets/empty_words.dart';
import 'package:lexicon/ui/words/widgets/pause_banner.dart';
import 'package:lexicon/ui/words/widgets/word_list.dart';
import 'package:lexicon/ui/words/widgets/word_search.dart';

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
      case AddWordCompleted(needsAiSetup: true):
        await _offerAiSetup(
          context,
          'Your word is saved and will be filled once you set up AI.',
        );
      case FromTextSaved(needsAiSetup: true):
        await _offerAiSetup(
          context,
          'Your words are saved and will be filled once you set up AI.',
        );
    }
  }

  Future<void> _offerAiSetup(BuildContext context, String savedMessage) async {
    final shouldOpenSettings = await showAiSetupDialog(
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
          drawer: const AppDrawer(current: AppSection.dictionary),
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
                              ? const EmptyState(
                                  title: 'No words found',
                                  message: 'Try another word or category.',
                                )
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
