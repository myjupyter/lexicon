import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/word_entry.dart';
import '../view_models/word_details_bloc.dart';
import 'sense_card.dart';

class WordDetailsScreen extends StatelessWidget {
  const WordDetailsScreen({super.key});

  static Route<void> route(String wordId) => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) =>
          WordDetailsBloc(words: context.read<WordRepository>(), wordId: wordId)
            ..add(const WordDetailsRequested()),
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
            if (state case WordDetailsLoaded(:final entry))
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDeletion(context, entry.lemma),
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
          WordDetailsLoaded(:final entry) => _WordCard(entry: entry),
        },
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.entry});

  final WordEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryText = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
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
          Text(entry.lemma, style: theme.textTheme.headlineMedium),
          Text(entry.transcription, style: secondaryText),
          if (entry.wasEnteredDifferently)
            Text('Entered as “${entry.enteredWord}”', style: secondaryText),
          for (final sense in entry.senses) SenseCard(sense: sense),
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
