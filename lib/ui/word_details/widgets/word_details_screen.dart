import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/conjugation/widgets/conjugation_screen.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/confirmation_dialog.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/page_column.dart';
import 'package:lexicon/ui/core/run_state_text.dart';
import 'package:lexicon/ui/core/learning_ring.dart';
import 'package:lexicon/ui/core/score_ring.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/settings/widgets/ai_model_screen.dart';
import 'package:lexicon/ui/word_details/view_models/word_categories_bloc.dart';
import 'package:lexicon/ui/word_details/view_models/word_details_bloc.dart';
import 'package:lexicon/ui/word_details/view_models/word_practice_bloc.dart';
import 'package:lexicon/ui/word_details/view_models/word_texts_bloc.dart';
import 'package:lexicon/ui/word_details/widgets/other_variants.dart';
import 'package:lexicon/ui/word_details/widgets/run_state_card.dart';
import 'package:lexicon/ui/word_details/widgets/variant_choice.dart';
import 'package:lexicon/ui/word_details/widgets/word_categories_row.dart';
import 'package:lexicon/ui/word_details/widgets/word_groups.dart';
import 'package:lexicon/ui/word_details/widgets/word_texts.dart';

class WordDetailsScreen extends StatelessWidget {
  const WordDetailsScreen({super.key});

  static Route<void> route(String wordId, Language language) =>
      MaterialPageRoute(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => WordDetailsBloc(
                words: context.read<WordRepository>(),
                queue: context.read<WordQueue>(),
                wordId: wordId,
              )..add(const WordDetailsRequested()),
            ),
            BlocProvider(
              create: (context) => WordCategoriesBloc(
                categories: context.read<CategoryRepository>(),
                wordId: wordId,
                language: language,
              )..add(const WordCategoriesRequested()),
            ),
            BlocProvider(
              create: (context) => WordTextsBloc(
                contexts: context.read<ContextRepository>(),
                wordId: wordId,
              )..add(const WordTextsRequested()),
            ),
            BlocProvider(
              create: (context) => WordPracticeBloc(
                practice: context.read<Practice>(),
                wordId: wordId,
              )..add(const WordPracticeRequested()),
            ),
          ],
          child: const WordDetailsScreen(),
        ),
      );

  Future<void> _confirmDeletion(BuildContext context, String lemma) async {
    final bloc = context.read<WordDetailsBloc>();
    final isConfirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete “$lemma”?',
      message: 'The word will be removed with all its meanings.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (isConfirmed && !bloc.isClosed) {
      bloc.add(const WordDeletionConfirmed());
    }
  }

  Future<void> _confirmForgetting(BuildContext context, String lemma) async {
    final bloc = context.read<WordPracticeBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await ConfirmationDialog.show(
      context,
      title: 'Forgot “$lemma”?',
      message: 'Practice of this word will start again from zero.',
      confirmLabel: 'Start again',
    );
    if (isConfirmed && !bloc.isClosed) {
      bloc.add(const WordForgetConfirmed());
      messenger.showSnackBar(
        SnackBar(content: Text('“$lemma” will be practised from zero.')),
      );
    }
  }

  Future<void> _confirmRefill(BuildContext context, String lemma) async {
    final bloc = context.read<WordDetailsBloc>();
    final isConfirmed = await ConfirmationDialog.show(
      context,
      title: 'Refill “$lemma”?',
      message:
          'AI will write the meanings, examples and forms again. Categories, '
          'texts and practice progress stay. The word itself does not change: '
          'if it is the wrong word, delete it and add it again.',
      confirmLabel: 'Refill',
    );
    if (isConfirmed && !bloc.isClosed) {
      bloc.add(const WordRefillConfirmed());
    }
  }

  void _announceSaved(BuildContext context, List<String> lemmas) {
    final quoted = [for (final lemma in lemmas) '“$lemma”'].join(', ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (lemmas.length) {
          0 => 'This word is already in your dictionary.',
          1 => '$quoted is already in your dictionary.',
          _ => '$quoted are already in your dictionary.',
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WordDetailsBloc, WordDetailsState>(
      listenWhen: (previous, state) => switch (state) {
        WordDetailsDeleted() ||
        WordDetailsReplaced() ||
        WordDetailsRekeyed() => true,
        WordDetailsLoaded(:final notice?) =>
          previous is! WordDetailsLoaded || previous.notice != notice,
        _ => false,
      },
      listener: (context, state) {
        switch (state) {
          case WordDetailsReplaced(:final wordId, :final alreadySaved):
            _announceSaved(context, alreadySaved);
            Navigator.pushReplacement(
              context,
              WordDetailsScreen.route(
                wordId,
                context.read<WordCategoriesBloc>().language,
              ),
            );
          case WordDetailsRekeyed(:final wordId):
            // Without a transition: for the user it is the same screen.
            Navigator.replace(
              context,
              oldRoute: ModalRoute.of(context)!,
              newRoute: WordDetailsScreen.route(
                wordId,
                context.read<WordCategoriesBloc>().language,
              ),
            );
          case WordDetailsLoaded(:final notice?):
            switch (notice) {
              case AlreadySavedNotice(:final lemmas):
                _announceSaved(context, lemmas);
              case AddedSeparatelyNotice(:final lemma):
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('“$lemma” was added to your dictionary.'),
                  ),
                );
            }
          default:
            Navigator.pop(context);
        }
      },
      builder: (context, state) => _WordPage(
        state: state,
        menu: switch (state) {
          WordDetailsLoaded(:final saved) => _WordMenu(
            isPractised: context.watch<WordPracticeBloc>().state.isPractised,
            onForget: () => _confirmForgetting(context, saved.word.headword),
            onRefill: saved.canBeRefilled
                ? () => _confirmRefill(context, saved.word.headword)
                : null,
            onDelete: () => _confirmDeletion(context, saved.word.headword),
          ),
          _ => null,
        },
      ),
    );
  }
}

class _WordPage extends StatefulWidget {
  const _WordPage({required this.state, required this.menu});

  final WordDetailsState state;
  final Widget? menu;

  @override
  State<_WordPage> createState() => _WordPageState();
}

class _WordPageState extends State<_WordPage> {
  final _headwordKey = GlobalKey();
  bool _isHeadwordHidden = false;

  bool _track(ScrollMetrics metrics, int depth) {
    final headword = _headwordKey.currentContext?.size;
    if (depth != 0 || headword == null) return false;
    final isHidden = metrics.pixels >= headword.height;
    if (isHidden != _isHeadwordHidden) {
      setState(() => _isHeadwordHidden = isHidden);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: _isHeadwordHidden
            ? theme.colorScheme.secondaryContainer
            : theme.colorScheme.surface,
        title: switch (state) {
          WordDetailsLoaded(:final saved) when _isHeadwordHidden => Text(
            saved.word.headword,
          ),
          _ => null,
        },
        actions: [?widget.menu],
      ),
      body: switch (state) {
        WordDetailsLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        WordDetailsMissing() => const EmptyState(
          title: 'This word is no longer saved.',
        ),
        WordDetailsDeleted() ||
        WordDetailsReplaced() ||
        WordDetailsRekeyed() => const SizedBox.shrink(),
        WordDetailsLoaded(:final saved) =>
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) =>
                _track(notification.metrics, notification.depth),
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (notification) =>
                  _track(notification.metrics, notification.depth),
              child: _WordCard(saved: saved, headwordKey: _headwordKey),
            ),
          ),
      },
    );
  }
}

enum _WordAction { refill, forget, delete }

class _WordMenu extends StatelessWidget {
  const _WordMenu({
    required this.isPractised,
    required this.onForget,
    required this.onRefill,
    required this.onDelete,
  });

  final bool isPractised;
  final VoidCallback onForget;
  final VoidCallback? onRefill;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<_WordAction>(
      tooltip: 'More',
      icon: const Icon(Icons.more_horiz),
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 200),
      color: colors.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: cardRadius),
      onSelected: (action) => switch (action) {
        _WordAction.refill => onRefill?.call(),
        _WordAction.forget => onForget(),
        _WordAction.delete => onDelete(),
      },
      itemBuilder: (_) => [
        if (onRefill != null)
          const PopupMenuItem(
            value: _WordAction.refill,
            child: ListTile(
              leading: Icon(Icons.auto_awesome_outlined),
              title: Text('Refill with AI'),
            ),
          ),
        if (isPractised)
          const PopupMenuItem(
            value: _WordAction.forget,
            child: ListTile(
              leading: Icon(Icons.restart_alt),
              title: Text('I forgot this word'),
            ),
          ),
        PopupMenuItem(
          value: _WordAction.delete,
          child: ListTile(
            iconColor: colors.error,
            textColor: colors.error,
            leading: const Icon(Icons.delete_outline),
            title: const Text('Delete word'),
          ),
        ),
      ],
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.saved, required this.headwordKey});

  final SavedWord saved;
  final Key headwordKey;

  String? _stateTextFor(int index) {
    final groups = saved.word.groups;
    final run = saved.run;
    if (groups[index].senses != null || run == null) return null;
    final isCurrent =
        index == groups.indexWhere((group) => group.senses == null);
    return _progressText(run, isCurrent: isCurrent);
  }

  String? _detailsStateTextFor(int index) {
    final groups = saved.word.groups;
    final run = saved.run;
    if (!_awaitsDetails(groups[index]) || saved.isFinished) return null;
    final isCurrent =
        groups.every((group) => group.senses != null) &&
        index == groups.indexWhere(_awaitsDetails);
    return _progressText(run!, isCurrent: isCurrent);
  }

  bool _awaitsDetails(WordGroup group) =>
      group.expectsDetails && group.details == null;

  String _progressText(PipelineRun run, {required bool isCurrent}) {
    if (isCurrent) return runStateText(run, saved.word.studiedLanguage);
    return run.status == PipelineStatus.failed ? 'Not filled yet' : 'Waiting';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryText = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final word = saved.word;
    final texts = context.watch<WordTextsBloc>().state;
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomSafePadding(context)),
      child: PageColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        word.headword,
                        key: headwordKey,
                        style: theme.headwordStyle,
                      ),
                      _CardSource(word.filledBy),
                    ],
                  ),
                ),
                if (word.score case final score?)
                  LearningRing(
                    score,
                    language: word.studiedLanguage,
                    isLearned: word.isLearned,
                    size: ScoreRingSize.large,
                  ),
              ],
            ),
            if (word.wasEnteredDifferently)
              Text('Entered as “${word.enteredWord}”', style: secondaryText),
            const WordCategoriesRow(),
            if (!saved.isFinished)
              RunStateCard(
                run: saved.run!,
                language: word.studiedLanguage,
                onRetry: () => context.read<WordDetailsBloc>().add(
                  const WordRetryRequested(),
                ),
                onAcceptSuggestion: () => context.read<WordDetailsBloc>().add(
                  const WordSuggestionAccepted(),
                ),
                onOpenSettings: () =>
                    Navigator.push(context, AiModelScreen.route()),
              ),
            if (saved.run?.error == StepError.ambiguous)
              VariantChoice(
                variants: word.variants,
                onConfirmed: (variants) => context.read<WordDetailsBloc>().add(
                  WordVariantsChosen(variants),
                ),
              ),
            if (word.groups.isNotEmpty)
              WordGroups(
                language: word.studiedLanguage,
                hasTranslations: word.studiedLanguage != word.nativeLanguage,
                groups: word.groups,
                metSenses: texts.metSenses,
                onToggleLearning: (sense) => context
                    .read<WordDetailsBloc>()
                    .add(WordSenseToggled(sense)),
                stateTexts: [
                  for (var index = 0; index < word.groups.length; index++)
                    _stateTextFor(index),
                ],
                detailsStateTexts: [
                  for (var index = 0; index < word.groups.length; index++)
                    _detailsStateTextFor(index),
                ],
                onConjugate: (groupIndex) => Navigator.push(
                  context,
                  ConjugationScreen.route(word.id, groupIndex),
                ),
              ),
            if (texts.texts.isNotEmpty) WordTexts(texts: texts.texts),
            if (word.lemma != null && word.variants.isNotEmpty)
              OtherVariants(
                variants: word.variants,
                onAdded: (variant) => context.read<WordDetailsBloc>().add(
                  WordVariantAdded(variant),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CardSource extends StatelessWidget {
  const _CardSource(this.model);

  final String? model;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: 6,
      children: [
        Icon(
          model == null ? Icons.edit_outlined : Icons.auto_awesome_outlined,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        Flexible(
          child: Text(
            model == null ? 'Added manually' : 'AI · $model',
            style: theme.counterStyle,
          ),
        ),
      ],
    );
  }
}
