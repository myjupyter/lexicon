import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/context_repository.dart';
import '../../../data/repositories/language_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/gap_task.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/gaps/gap_preparation.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../../domain/use_cases/practice/review/reviews.dart';
import '../../core/adaptive_modal.dart';
import '../../core/run_state_text.dart';
import '../../core/theme.dart';
import '../../core/word_labels.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../view_models/gap_session_bloc.dart';
import 'practice_card_parts.dart';
import 'session_summary_view.dart';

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
        contexts: context.read<ContextRepository>(),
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
        appBar: AppBar(
          title: const Text('Fill the gaps'),
          actions: [
            if (state case GapSessionCard(:final number, :final total))
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text('$number of $total'),
              ),
          ],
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
            children: [for (final word in words) ListTile(title: Text(word))],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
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
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            Text(
              error == StepError.missingKey
                  ? 'Add a Gemini API key to get sentences'
                  : stepErrorText(error),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            FilledButton(
              onPressed: () => context.read<GapSessionBloc>().add(
                const GapSessionRequested(),
              ),
              child: const Text('Retry'),
            ),
            if (isFixedInSettings(error))
              TextButton(
                onPressed: () => Navigator.push(context, AiModelScreen.route()),
                child: const Text('Open settings'),
              ),
          ],
        ),
      ),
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
    final muted = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return PracticeCardLayout(
      children: [
        Text(
          card.isSecondLook
              ? '${card.partOfSpeech.label} · Once more'
              : card.partOfSpeech.label,
          textAlign: TextAlign.center,
          style: muted,
        ),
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
        if (card.isFailed)
          Text(
            'Could not save the answer, try again',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.error),
          ),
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

  Widget _field() => TextField(
    controller: _input,
    focusNode: _focus,
    autofocus: true,
    autocorrect: false,
    enableSuggestions: false,
    textInputAction: TextInputAction.done,
    onSubmitted: (_) => _check(),
    decoration: InputDecoration(
      border: const OutlineInputBorder(),
      labelText: 'Word',
      errorText: widget.card.isWrongForm
          ? 'Right word, change its form'
          : widget.card.isWrong
          ? 'Not quite, try again'
          : null,
    ),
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
            TextSpan(
              text: card.task.answer,
              style: TextStyle(
                color: theme.colorScheme.accentText,
                fontWeight: FontWeight.bold,
              ),
            ),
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
