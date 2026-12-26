import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/context_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/practice.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../../domain/use_cases/practice/review/reviews.dart';
import '../../core/adaptive_modal.dart';
import '../../core/word_labels.dart';
import '../view_models/card_session_bloc.dart';

class CardSessionScreen extends StatelessWidget {
  const CardSessionScreen({super.key});

  static Route<void> route(
    BuildContext context,
    Language language,
    SessionKind kind,
  ) => adaptiveScreenRoute(
    context,
    builder: (context) => BlocProvider(
      create: (context) => CardSessionBloc(
        practice: context.read<Practice>(),
        reviews: context.read<Reviews>(),
        words: context.read<WordRepository>(),
        contexts: context.read<ContextRepository>(),
        language: language,
        kind: kind,
      )..add(const CardSessionRequested()),
      child: const CardSessionScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CardSessionBloc, CardSessionState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text('Cards'),
          actions: [
            if (state case CardSessionCard(:final number, :final total))
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text('$number of $total'),
              ),
          ],
        ),
        body: switch (state) {
          CardSessionLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          CardSessionCard() => _CardView(
            key: ValueKey((state.question.wordId, state.isSecondLook)),
            card: state,
          ),
          CardSessionSummary() => _Summary(summary: state),
        },
      ),
    );
  }
}

class _CardView extends StatefulWidget {
  const _CardView({super.key, required this.card});

  final CardSessionCard card;

  @override
  State<_CardView> createState() => _CardViewState();
}

class _CardViewState extends State<_CardView> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void didUpdateWidget(_CardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.hintsLeft != oldWidget.card.hintsLeft) {
      _input.text = widget.card.hint;
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send(CardSessionEvent event) =>
      context.read<CardSessionBloc>().add(event);

  void _check() {
    _send(AnswerChecked(_input.text));
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = widget.card;
    final question = card.question;
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(
                  card.isSecondLook
                      ? '${question.partOfSpeech.label} · Once more'
                      : question.partOfSpeech.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  question.prompt,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                if (card.result case final result?)
                  ..._answer(theme, result)
                else if (card.options == null)
                  _field(),
                const Spacer(),
                if (card.isFailed)
                  Text(
                    'Could not save the answer, try again',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                if (card.result != null)
                  _next
                else if (card.options case final options?)
                  ..._choice(options)
                else
                  ..._typingActions(),
              ],
            ),
          ),
        ),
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
      errorText: widget.card.isWrong ? 'Not quite, try again' : null,
    ),
  );

  List<Widget> _typingActions() {
    final card = widget.card;
    return [
      FilledButton(onPressed: _check, child: const Text('Check')),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          if (card.hintsLeft > 0)
            TextButton(
              onPressed: () => _send(HintRequested(_input.text)),
              child: Text('Hint (${card.hintsLeft})'),
            ),
          if (card.canChoose)
            TextButton(
              onPressed: () => _send(const ChoiceRequested()),
              child: const Text('Choose from words'),
            ),
          _showAnswer,
        ],
      ),
    ];
  }

  List<Widget> _choice(List<String> options) => [
    Column(
      spacing: 8,
      children: [
        for (var first = 0; first < options.length; first += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(child: _option(options[first])),
                Expanded(
                  child: first + 1 < options.length
                      ? _option(options[first + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    ),
    _showAnswer,
  ];

  Widget _option(String option) => OutlinedButton(
    onPressed: () => _send(OptionChosen(option)),
    child: Text(option, textAlign: TextAlign.center),
  );

  Widget get _next => FilledButton(
    autofocus: true,
    onPressed: () => _send(const NextCardRequested()),
    child: const Text('Next'),
  );

  Widget get _showAnswer => TextButton(
    onPressed: () => _send(const AnswerRevealed()),
    child: const Text('Show answer'),
  );

  List<Widget> _answer(ThemeData theme, ReviewResult result) => [
    Text(
      switch (result) {
        ReviewResult.typed ||
        ReviewResult.hinted ||
        ReviewResult.chosen => 'Correct',
        ReviewResult.accent => 'Correct, but check the accents',
        ReviewResult.wrongChoice => 'Wrong choice',
        ReviewResult.revealed || ReviewResult.forgotten => 'The answer is',
      },
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium?.copyWith(
        color: result.scoreHalves == 0
            ? theme.colorScheme.error
            : theme.colorScheme.primary,
      ),
    ),
    Text(
      widget.card.question.answer,
      textAlign: TextAlign.center,
      style: theme.textTheme.headlineMedium,
    ),
    Text(
      widget.card.question.transcription,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyLarge,
    ),
  ];
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary});

  final CardSessionSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          spacing: 12,
          children: [
            Text(
              summary.total == 0
                  ? 'Nothing to practise right now'
                  : 'Session finished',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (summary.total > 0) ...[
              Text('Scored 1: ${summary.full}'),
              Text('Scored 0.5: ${summary.helped}'),
              Text('Scored 0: ${summary.failed}'),
            ],
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
