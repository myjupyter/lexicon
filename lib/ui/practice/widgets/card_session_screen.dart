import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/practice/view_models/card_session_bloc.dart';
import 'package:lexicon/ui/practice/widgets/practice_card_parts.dart';
import 'package:lexicon/ui/practice/widgets/session_summary_view.dart';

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
        appBar: SessionAppBar(
          title: 'Cards',
          position: switch (state) {
            CardSessionCard(:final number, :final total) => (number, total),
            _ => null,
          },
        ),
        body: switch (state) {
          CardSessionLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          CardSessionCard() => _CardView(
            key: ValueKey((state.question.wordId, state.isSecondLook)),
            card: state,
          ),
          CardSessionSummary() => SessionSummaryView(
            results: state,
            language: context.read<CardSessionBloc>().language,
          ),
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
    return PracticeCardLayout(
      children: [
        PartOfSpeechLabel(
          question.partOfSpeech,
          isSecondLook: card.isSecondLook,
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
        if (card.result == null && card.isScoredToday && !card.isSecondLook)
          const ScoredTodayNote(),
        if (card.isFailed) const SaveError(),
        if (card.result != null)
          _next
        else if (card.options case final options?)
          ..._choice(options)
        else
          ..._typingActions(),
      ],
    );
  }

  Widget _field() => AnswerField(
    controller: _input,
    focusNode: _focus,
    onSubmitted: _check,
    attemptsLeft: widget.card.attemptsLeft,
    problem: widget.card.isWrong ? 'Not quite' : null,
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
    OptionGrid(
      options: options,
      onChosen: (option) => _send(OptionChosen(option)),
    ),
    _showAnswer,
  ];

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
    ResultTitle(result),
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
