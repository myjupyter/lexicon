import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repositories/category_repository.dart';
import '../data/repositories/context_repository.dart';
import '../data/repositories/language_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/word_repository.dart';
import '../data/services/notifications/reminder_service.dart';
import '../domain/models/language.dart';
import '../domain/use_cases/context/text_translator.dart';
import '../domain/use_cases/practice/practice.dart';
import '../domain/use_cases/practice/review/reviews.dart';
import '../domain/use_cases/word_queue.dart';
import 'core/theme.dart';
import 'languages/view_models/languages_bloc.dart';
import 'languages/widgets/language_selection_screen.dart';
import 'practice/widgets/practice_screen.dart';
import 'words/view_models/words_bloc.dart';
import 'words/widgets/words_screen.dart';

class LexiconApp extends StatefulWidget {
  const LexiconApp({
    super.key,
    required this.settingsRepository,
    required this.languageRepository,
    required this.wordRepository,
    required this.categoryRepository,
    required this.wordQueue,
    required this.textTranslator,
    required this.contextRepository,
    required this.practice,
    required this.reviews,
    required this.reminders,
  });

  final SettingsRepository settingsRepository;
  final LanguageRepository languageRepository;
  final WordRepository wordRepository;
  final CategoryRepository categoryRepository;
  final WordQueue wordQueue;
  final TextTranslator textTranslator;
  final ContextRepository contextRepository;
  final Practice practice;
  final Reviews reviews;
  final ReminderService reminders;

  @override
  State<LexiconApp> createState() => _LexiconAppState();
}

class _LexiconAppState extends State<LexiconApp> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<Language> _reminderTaps;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.wordQueue.wake()),
    );
    _reminderTaps = widget.reminders.opened.listen(_openPractice);
  }

  Future<void> _openPractice(Language language) async {
    final studied = (await widget.languageRepository.selection()).studied;
    if (!studied.contains(language)) return;
    await widget.languageRepository.activate(language);
    _navigator.currentState
      ?..popUntil((route) => route.isFirst)
      ..push(PracticeScreen.route(language));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_reminderTaps.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.settingsRepository),
        RepositoryProvider.value(value: widget.wordRepository),
        RepositoryProvider.value(value: widget.categoryRepository),
        RepositoryProvider.value(value: widget.wordQueue),
        RepositoryProvider.value(value: widget.textTranslator),
        RepositoryProvider.value(value: widget.contextRepository),
        RepositoryProvider.value(value: widget.practice),
        RepositoryProvider.value(value: widget.reviews),
        RepositoryProvider.value(value: widget.reminders),
      ],
      child: BlocProvider(
        create: (_) =>
            LanguagesBloc(widget.languageRepository)
              ..add(const LanguagesRequested()),
        child: MaterialApp(
          navigatorKey: _navigator,
          title: 'Lexicon',
          theme: appTheme(Brightness.light),
          darkTheme: appTheme(Brightness.dark),
          home: const _Home(),
        ),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguagesBloc, LanguagesState>(
      builder: (context, state) {
        final selection = state.selection;
        if (selection == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final active = selection.active;
        if (active == null) return const LanguageSelectionScreen();
        return BlocProvider(
          key: ValueKey(active),
          create: (context) => WordsBloc(
            language: active,
            words: context.read<WordRepository>(),
            categories: context.read<CategoryRepository>(),
            queue: context.read<WordQueue>(),
          )..add(const WordsRequested()),
          child: const WordsScreen(),
        );
      },
    );
  }
}
