import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/conjugation.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/section_title.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../../word_details/widgets/run_state_card.dart';
import '../view_models/conjugation_bloc.dart';

class ConjugationScreen extends StatelessWidget {
  const ConjugationScreen({super.key});

  static Route<void> route(String wordId, int groupIndex) => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) => ConjugationBloc(
        words: context.read<WordRepository>(),
        queue: context.read<WordQueue>(),
        wordId: wordId,
        groupIndex: groupIndex,
      )..add(const ConjugationRequested()),
      child: const ConjugationScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conjugation')),
      body: BlocBuilder<ConjugationBloc, ConjugationState>(
        builder: (context, state) => switch (state) {
          ConjugationLoading() || ConjugationPending(run: null) => const Center(
            child: CircularProgressIndicator(),
          ),
          ConjugationUnavailable() => const Center(
            child: Text('This conjugation is no longer available.'),
          ),
          ConjugationPending(:final lemma, :final language, :final run?) =>
            _Page(
              lemma: lemma,
              children: [
                RunStateCard(
                  run: run,
                  language: language,
                  onRetry: () => context.read<ConjugationBloc>().add(
                    const ConjugationRetryRequested(),
                  ),
                  onAcceptSuggestion: () {},
                  onOpenSettings: () =>
                      Navigator.push(context, AiModelScreen.route()),
                ),
              ],
            ),
          ConjugationReady(:final lemma, :final tenses) => _Page(
            lemma: lemma,
            children: [
              for (final mood in Mood.values)
                if (tenses.any((tense) => tense.mood == mood)) ...[
                  SectionTitle(_moodLabel(mood)),
                  for (final tense in tenses)
                    if (tense.mood == mood) _TenseCard(tense),
                ],
            ],
          ),
        },
      ),
    );
  }

  static String _moodLabel(Mood mood) => switch (mood) {
    Mood.indicative => 'Indicative',
    Mood.conditional => 'Conditional',
    Mood.subjunctive => 'Subjunctive',
    Mood.imperative => 'Imperative',
  };
}

class _Page extends StatelessWidget {
  const _Page({required this.lemma, required this.children});

  final String lemma;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(lemma, style: Theme.of(context).textTheme.headlineMedium),
          ...children,
        ],
      ),
    );
  }
}

class _TenseCard extends StatelessWidget {
  const _TenseCard(this.tense);

  final Tense tense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(tense.name, style: theme.textTheme.titleMedium),
            for (final cell in tense.cells)
              Text(cell, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
