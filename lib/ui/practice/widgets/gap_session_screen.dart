import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_preparation.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/run_state_text.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/core/word_labels.dart';
import 'package:lexicon/ui/settings/widgets/ai_model_screen.dart';
import 'package:lexicon/ui/practice/view_models/gap_session_bloc.dart';
import 'package:lexicon/ui/practice/widgets/practice_card_parts.dart';
import 'package:lexicon/ui/practice/widgets/session_summary_view.dart';

class GapSessionScreen extends StatelessWidget {
  const GapSessionScreen({super.key});

  static Route<void> route(
    BuildContext context,
    Language language,
    SessionKind kind,
  ) => adaptiveScreenRoute(
    context,
    builder: (context) => BlocProvider(
      create: (context) => GapSessionBloc(
        practice: context.read<Practice>(),
        reviews: context.read<Reviews>(),
        gaps: context.read<GapPreparation>(),
        words: context.read<WordRepository>(),
        languages: context.read<LanguageRepository>(),
        language: language,
        kind: kind,
      )..add(const GapSessionRequested()),
      child: const GapSessionScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GapSessionBloc, GapSessionState>(
      builder: (context, state) => Scaffold(
        appBar: SessionAppBar(
          title: 'Fill the gaps',
          position: switch (state) {
            GapSessionCard(:final number, :final total) => (number, total),
            _ => null,
          },
        ),
        body: switch (state) {
          GapSessionLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          GapSessionPreparing() => _PreparationView(preparation: state),
          GapSessionFailed(:final error) => _FailureView(error: error),
          GapSessionCard() => _CardView(
            key: ValueKey((state.task.wordId, state.isSecondLook)),
            card: state,
          ),
          GapSessionSummary() => SessionSummaryView(
            results: state,
            language: context.read<GapSessionBloc>().language,
          ),
        },
      ),
    );
  }
}

class _PreparationView extends StatelessWidget {
  const _PreparationView({required this.preparation});

  final GapSessionPreparing preparation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final GapSessionPreparing(:words, :isReady, :leftOut) = preparation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Words in this session',
            style: theme.textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final (:headword, :partOfSpeech, :meaning) in words)
                ListTile(
                  title: Text(headword, style: theme.itemTitleStyle),
                  subtitle: Text(
                    '${partOfSpeech.label} · $meaning',
                    style: theme.translationStyle,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomSafePadding(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (!isReady) ...[
                const LinearProgressIndicator(),
                const Text('Preparing sentences…', textAlign: TextAlign.center),
              ],
              if (leftOut > 0)
                Text(
                  leftOut == 1
                      ? '1 word has no sentence and was left out'
                      : '$leftOut words have no sentence and were left out',
                  textAlign: TextAlign.center,
                ),
              FilledButton(
                onPressed: isReady
                    ? () => context.read<GapSessionBloc>().add(
                        const GapSessionStarted(),
                      )
                    : null,
                child: const Text('Start'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.error});

  final StepError error;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      illustration: Icon(
        Icons.error_outline,
        size: 48,
        color: Theme.of(context).colorScheme.error,
      ),
      title: error == StepError.missingKey
          ? 'Set up AI to get sentences'
          : stepErrorText(error),
      actions: [
        FilledButton(
          onPressed: () =>
              context.read<GapSessionBloc>().add(const GapSessionRequested()),
          child: const Text('Retry'),
        ),
        if (isFixedInSettings(error))
          TextButton(
            onPressed: () => Navigator.push(context, AiModelScreen.route()),
            child: const Text('Open settings'),
          ),
      ],
    );
  }
}

class _CardView extends StatefulWidget {
  const _CardView({super.key, required this.card});

  final GapSessionCard card;

  @override
  State<_CardView> createState() => _CardViewState();
}

class _CardViewState extends State<_CardView> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send(GapSessionEvent event) =>
      context.read<GapSessionBloc>().add(event);

  void _check() {
    _send(GapAnswerChecked(_input.text));
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = widget.card;
    return PracticeCardLayout(
      children: [
        PartOfSpeechLabel(card.partOfSpeech, isSecondLook: card.isSecondLook),
        if (card.result case final result?)
          ..._answer(theme, result)
        else ...[
          Text(
            card.task.sentence,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          if (card.clue case final clue?)
            Text(
              clue,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          if (card.options == null) _field(),
        ],
        const Spacer(),
        if (card.result == null && card.isScoredToday && !card.isSecondLook)
          const ScoredTodayNote(),
        if (card.isFailed) const SaveError(),
        if (card.result != null)
          FilledButton(
            autofocus: true,
            onPressed: () => _send(const NextGapRequested()),
            child: const Text('Next'),
          )
        else if (card.options case final options?) ...[
          OptionGrid(
            options: options,
            onChosen: (option) => _send(GapOptionChosen(option)),
          ),
          _helpActions(canChoose: false),
        ] else ...[
          FilledButton(onPressed: _check, child: const Text('Check')),
          _helpActions(canChoose: true),
        ],
      ],
    );
  }

  Widget _field() => AnswerField(
    controller: _input,
    focusNode: _focus,
    onSubmitted: _check,
    attemptsLeft: widget.card.attemptsLeft,
    problem: widget.card.isWrongForm
        ? 'Right word, change its form'
        : widget.card.isWrong
        ? 'Not quite'
        : null,
  );

  Widget _helpActions({required bool canChoose}) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    children: [
      if (widget.card.clue == null)
        TextButton(
          onPressed: () => _send(const TranslationRequested()),
          child: const Text('Translation'),
        ),
      if (canChoose)
        TextButton(
          onPressed: () => _send(const GapChoiceRequested()),
          child: const Text('Choose an option'),
        ),
      TextButton(
        onPressed: () => _send(const GapAnswerRevealed()),
        child: const Text('Show answer'),
      ),
    ],
  );

  List<Widget> _answer(ThemeData theme, ReviewResult result) {
    final card = widget.card;
    final [before, after] = card.task.sentence.split(sentenceGap);
    return [
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: before),
            TextSpan(text: card.task.answer, style: theme.answerSpanStyle),
            TextSpan(text: after),
          ],
        ),
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall,
      ),
      if (card.task.translation case final translation?
          when card.showsTranslation)
        Text(
          translation,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ResultTitle(result),
      Text(
        card.headword,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineMedium,
      ),
      Text(
        card.transcription,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyLarge,
      ),
    ];
  }
}
