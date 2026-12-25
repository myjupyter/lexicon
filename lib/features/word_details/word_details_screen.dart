import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/word_entry.dart';
import '../../services/word_service.dart';
import 'sense_card.dart';
import 'word_details_bloc.dart';

class WordDetailsScreen extends StatelessWidget {
  const WordDetailsScreen({super.key});

  static Route<void> route(String wordId) => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) =>
          WordDetailsBloc(words: context.read<WordService>(), wordId: wordId)
            ..add(const WordDetailsRequested()),
      child: const WordDetailsScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordDetailsBloc, WordDetailsState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(),
        body: switch (state) {
          WordDetailsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          WordDetailsMissing() => const Center(
            child: Text('This word is no longer saved.'),
          ),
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
