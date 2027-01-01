import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/page_column.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/settings/widgets/ai_model_screen.dart';
import 'package:lexicon/ui/word_details/widgets/run_state_card.dart';
import 'package:lexicon/ui/conjugation/view_models/conjugation_bloc.dart';
import 'package:lexicon/ui/conjugation/widgets/tense_tabs.dart';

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
      appBar: const PageAppBar(title: 'Conjugation'),
      body: BlocConsumer<ConjugationBloc, ConjugationState>(
        listener: (context, state) {
          if (state case ConjugationRekeyed(:final wordId)) {
            Navigator.replace(
              context,
              oldRoute: ModalRoute.of(context)!,
              newRoute: ConjugationScreen.route(
                wordId,
                context.read<ConjugationBloc>().groupIndex,
              ),
            );
          }
        },
        builder: (context, state) => switch (state) {
          ConjugationLoading() ||
          ConjugationRekeyed() ||
          ConjugationPending(
            run: null,
          ) => const Center(child: CircularProgressIndicator()),
          ConjugationUnavailable() => const EmptyState(
            title: 'This conjugation is no longer available.',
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
          ConjugationReady(:final lemma, :final tenses) => TenseTabs(
            lemma: lemma,
            tenses: tenses,
          ),
        },
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.lemma, required this.children});

  final String lemma;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomSafePadding(context)),
      child: PageColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(lemma, style: Theme.of(context).headwordStyle),
            ...children,
          ],
        ),
      ),
    );
  }
}
