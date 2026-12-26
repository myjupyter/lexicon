import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/run_state_text.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../view_models/word_categories_bloc.dart';
import '../view_models/word_details_bloc.dart';
import 'run_state_card.dart';
import 'word_categories_row.dart';
import 'word_groups.dart';

class WordDetailsScreen extends StatelessWidget {
  const WordDetailsScreen({super.key});

  static Route<void> route(String wordId, Language language) =>
      MaterialPageRoute(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => WordDetailsBloc(
                words: context.read<WordRepository>(),
                queue: context.read<WordQueue>(),
                wordId: wordId,
              )..add(const WordDetailsRequested()),
            ),
            BlocProvider(
              create: (context) => WordCategoriesBloc(
                categories: context.read<CategoryRepository>(),
                wordId: wordId,
                language: language,
              )..add(const WordCategoriesRequested()),
            ),
          ],
          child: const WordDetailsScreen(),
        ),
      );

  Future<void> _confirmDeletion(BuildContext context, String lemma) async {
    final bloc = context.read<WordDetailsBloc>();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(lemma: lemma),
    );
    if ((isConfirmed ?? false) && !bloc.isClosed) {
      bloc.add(const WordDeletionConfirmed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WordDetailsBloc, WordDetailsState>(
      listenWhen: (_, state) =>
          state is WordDetailsDeleted || state is WordDetailsReplaced,
      listener: (context, state) {
        if (state case WordDetailsReplaced(:final wordId)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('This word is already in your dictionary.'),
            ),
          );
          Navigator.pushReplacement(
            context,
            WordDetailsScreen.route(
              wordId,
              context.read<WordCategoriesBloc>().language,
            ),
          );
        } else {
          Navigator.pop(context);
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          actions: [
            if (state case WordDetailsLoaded(:final saved))
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDeletion(context, saved.word.headword),
              ),
          ],
        ),
        body: switch (state) {
          WordDetailsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          WordDetailsMissing() => const Center(
            child: Text('This word is no longer saved.'),
          ),
          WordDetailsDeleted() ||
          WordDetailsReplaced() => const SizedBox.shrink(),
          WordDetailsLoaded(:final saved) => _WordCard(saved: saved),
        },
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.saved});

  final SavedWord saved;

  String? _stateTextFor(int index) {
    final groups = saved.word.groups;
    final run = saved.run;
    if (groups[index].senses != null || run == null) return null;
    if (index == groups.indexWhere((group) => group.senses == null)) {
      return runStateText(run, saved.word.studiedLanguage);
    }
    return run.status == PipelineStatus.failed ? 'Not filled yet' : 'Waiting';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryText = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final word = saved.word;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(word.headword, style: theme.textTheme.headlineMedium),
          if (word.wasEnteredDifferently)
            Text('Entered as “${word.enteredWord}”', style: secondaryText),
          const WordCategoriesRow(),
          if (!saved.isFinished)
            RunStateCard(
              run: saved.run!,
              language: word.studiedLanguage,
              onRetry: () => context.read<WordDetailsBloc>().add(
                const WordRetryRequested(),
              ),
              onAcceptSuggestion: () => context.read<WordDetailsBloc>().add(
                const WordSuggestionAccepted(),
              ),
              onOpenSettings: () =>
                  Navigator.push(context, AiModelScreen.route()),
            ),
          if (word.groups.isNotEmpty)
            WordGroups(
              language: word.studiedLanguage,
              groups: word.groups,
              stateTexts: [
                for (var index = 0; index < word.groups.length; index++)
                  _stateTextFor(index),
              ],
            ),
        ],
      ),
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.lemma});

  final String lemma;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Delete “$lemma”?'),
      content: const Text('The word will be removed from your dictionary.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
