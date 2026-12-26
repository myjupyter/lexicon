import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/word.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../view_models/word_details_bloc.dart';
import 'word_group_section.dart';

class WordDetailsScreen extends StatelessWidget {
  const WordDetailsScreen({super.key});

  static Route<void> route(String wordId) => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) => WordDetailsBloc(
        words: context.read<WordRepository>(),
        queue: context.read<WordQueue>(),
        wordId: wordId,
      )..add(const WordDetailsRequested()),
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
      listenWhen: (_, state) => state is WordDetailsDeleted,
      listener: (context, _) => Navigator.pop(context),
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
          WordDetailsDeleted() => const SizedBox.shrink(),
          WordDetailsLoaded(:final saved) => _WordCard(saved: saved),
        },
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.saved});

  final SavedWord saved;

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
          for (final group in word.groups) WordGroupSection(group: group),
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
