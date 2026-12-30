import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/bottom_safe_padding.dart';
import '../../core/chevron_back_button.dart';
import '../../core/page_column.dart';
import '../../core/theme.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../../word_details/widgets/run_state_card.dart';
import '../view_models/conjugation_bloc.dart';
import 'tense_tabs.dart';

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
      appBar: AppBar(
        toolbarHeight: pageToolbarHeight,
        leading: const ChevronBackButton(),
        centerTitle: true,
        title: Text('Conjugation', style: Theme.of(context).barTitleStyle),
      ),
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
