import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/context_repository.dart';
import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/word.dart';
import '../../../domain/models/word_group.dart';
import '../../../domain/use_cases/practice/practice.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../conjugation/widgets/conjugation_screen.dart';
import '../../core/chevron_back_button.dart';
import '../../core/flat_card.dart';
import '../../core/page_column.dart';
import '../../core/run_state_text.dart';
import '../../core/theme.dart';
import '../../settings/widgets/ai_model_screen.dart';
import '../view_models/word_categories_bloc.dart';
import '../view_models/word_details_bloc.dart';
import '../view_models/word_practice_bloc.dart';
import '../view_models/word_texts_bloc.dart';
import 'other_variants.dart';
import 'run_state_card.dart';
import 'variant_choice.dart';
import 'word_categories_row.dart';
import 'word_groups.dart';
import 'word_texts.dart';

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
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(lemma: lemma),
    );
    if ((isConfirmed ?? false) && !bloc.isClosed) {
      bloc.add(const WordDeletionConfirmed());
    }
  }

  Future<void> _confirmForgetting(BuildContext context, String lemma) async {
    final bloc = context.read<WordPracticeBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ForgetDialog(lemma: lemma),
    );
    if ((isConfirmed ?? false) && !bloc.isClosed) {
      bloc.add(const WordForgetConfirmed());
      messenger.showSnackBar(
        SnackBar(content: Text('“$lemma” will be practised from zero.')),
      );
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
        WordDetailsDeleted() || WordDetailsReplaced() => true,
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
        toolbarHeight: pageToolbarHeight,
        leading: const ChevronBackButton(),
        centerTitle: true,
        scrolledUnderElevation: 0,
        backgroundColor: _isHeadwordHidden
            ? theme.colorScheme.secondaryContainer
            : theme.colorScheme.surface,
        title: switch (state) {
          WordDetailsLoaded(:final saved) when _isHeadwordHidden => Text(
            saved.word.headword,
            style: theme.barTitleStyle,
          ),
          _ => null,
        },
        actions: [?widget.menu],
      ),
      body: switch (state) {
        WordDetailsLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        WordDetailsMissing() => const Center(
          child: Text('This word is no longer saved.'),
        ),
        WordDetailsDeleted() ||
        WordDetailsReplaced() => const SizedBox.shrink(),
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

enum _WordAction { forget, delete }

class _WordMenu extends StatelessWidget {
  const _WordMenu({
    required this.isPractised,
    required this.onForget,
    required this.onDelete,
  });

  final bool isPractised;
  final VoidCallback onForget;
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
      shape: const RoundedRectangleBorder(borderRadius: flatCardRadius),
      onSelected: (action) => switch (action) {
        _WordAction.forget => onForget(),
        _WordAction.delete => onDelete(),
      },
      itemBuilder: (_) => [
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
      padding: EdgeInsets.only(
        bottom: 16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: PageColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(word.headword, key: headwordKey, style: theme.headwordStyle),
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

class _ForgetDialog extends StatelessWidget {
  const _ForgetDialog({required this.lemma});

  final String lemma;

  @override
  Widget build(BuildContext context) {
    return _ConfirmationDialog(
      title: 'Forgot “$lemma”?',
      message: 'Practice of this word will start again from zero.',
      confirmLabel: 'Start again',
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.lemma});

  final String lemma;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _ConfirmationDialog(
      title: 'Delete “$lemma”?',
      message: 'The word will be removed with all its meanings.',
      confirmLabel: 'Delete',
      confirmStyle: FilledButton.styleFrom(
        backgroundColor: colors.error,
        foregroundColor: colors.onError,
      ),
    );
  }
}

class _ConfirmationDialog extends StatelessWidget {
  const _ConfirmationDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.confirmStyle,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final ButtonStyle? confirmStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      insetPadding: const EdgeInsets.all(24),
      backgroundColor: theme.colorScheme.surfaceContainerLow,
      title: Text(title),
      titleTextStyle: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: confirmStyle,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
